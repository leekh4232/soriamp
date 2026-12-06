import AppKit
import SoriAmpCore

extension Notification.Name {
    /// 화면을 다시 그려야 할 때(재생 상태, 재생목록, 설정, 테마 변경)
    static let soriChanged = Notification.Name("SoriAmpChanged")
}

enum VisMode: String, CaseIterable {
    case spectrum
    case oscilloscope
    case artwork
    case off

    var label: String {
        switch self {
        case .spectrum: return "스펙트럼"
        case .oscilloscope: return "오실로스코프"
        case .artwork: return "앨범 아트"
        case .off: return "끄기"
        }
    }
}

/// 앱의 상태와 동작을 한곳에 모음. 모든 메서드는 메인 스레드에서 부름
final class PlayerController {
    static let shared = PlayerController()

    let engine = AudioEngine()
    let playlist = Playlist()
    private let defaults = UserDefaults.standard

    // MARK: 상태

    var volume: Double = 1.0 { didSet { engine.setVolume(volume); defaults.set(volume, forKey: "volume"); changed() } }
    var balance: Double = 0 { didSet { engine.setBalance(balance); defaults.set(balance, forKey: "balance"); changed() } }
    var eqBands: [Double] = Array(repeating: 0, count: 10) { didSet { applyEQ() } }
    var preamp: Double = 0 { didSet { applyEQ() } }
    var eqOn = true { didSet { applyEQ() } }
    var eqAuto = false { didSet { defaults.set(eqAuto, forKey: "eqAuto"); changed() } }
    /// EQ로 소리를 키우면 그만큼 전체를 낮춰 찌그러짐을 막음
    var eqHeadroom = true { didSet { applyEQ() } }
    var shuffle = false {
        didSet {
            if shuffle { playlist.resetShuffle() }
            defaults.set(shuffle, forKey: "shuffle")
            changed()
        }
    }
    var repeatOn = false { didSet { defaults.set(repeatOn, forKey: "repeat"); changed() } }
    var visMode: VisMode = .spectrum { didSet { defaults.set(visMode.rawValue, forKey: "visMode"); changed() } }
    var showRemaining = false { didSet { defaults.set(showRemaining, forKey: "showRemaining"); changed() } }
    var scrollTitle = true { didSet { defaults.set(scrollTitle, forKey: "scrollTitle"); changed() } }
    var visPeaks = true { didSet { defaults.set(visPeaks, forKey: "visPeaks"); changed() } }
    var visFalloff: Double = 0.6 { didSet { defaults.set(visFalloff, forKey: "visFalloff") } }
    var matchDeviceRate = true {
        didSet {
            engine.matchDeviceRate = matchDeviceRate
            defaults.set(matchDeviceRate, forKey: "matchDeviceRate")
            if !matchDeviceRate { OutputDevice.restoreOriginal() }
            changed()
        }
    }

    var userPresets: [EQPreset] = [] { didSet { savePresets() } }
    /// AUTO가 켜져 있을 때 곡별로 불러올 EQ (파일 경로 → 프리셋)
    var autoPresets: [String: EQPreset] = [:] { didSet { savePresets() } }

    var theme: Theme = .base291 { didSet { changed() } }

    /// 재생 중인 곡의 형식
    private(set) var kbps = 0
    private(set) var khz = 0
    private(set) var channels = 0
    /// 라디오 방송국이 보내는 현재 곡 제목
    private(set) var streamTitle: String?
    /// 지금 곡의 앨범 아트(없으면 nil)
    private(set) var artwork: NSImage?
    private var artworkToken = 0
    /// 유튜브·라디오 주소를 확인하는 동안 true
    private(set) var isResolving = false

    /// 잠깐 표시할 안내(탐색 위치, 볼륨 값, 오류)
    private(set) var flash: String?
    private var flashUntil = Date.distantPast

    var isPlaying: Bool { engine.state == .playing }
    var isPaused: Bool { engine.state == .paused }
    var currentTrack: Track? { playlist.currentTrack }

    private var resolveToken = 0

    private init() {
        engine.onFinish = { [weak self] in self?.trackFinished() }
        engine.onError = { [weak self] msg in self?.showFlash(msg, seconds: 5) }
        engine.onStreamTitle = { [weak self] title in
            self?.streamTitle = title
            self?.changed()
        }
    }

    func changed() {
        NotificationCenter.default.post(name: .soriChanged, object: nil)
    }

    func showFlash(_ text: String, seconds: Double = 1.5) {
        flash = text
        flashUntil = Date().addingTimeInterval(seconds)
        changed()
    }

    /// 표시할 안내. 시간이 지나면 nil
    var activeFlash: String? {
        guard let f = flash, Date() < flashUntil else { return nil }
        return f
    }

    var currentTime: Double { engine.currentTime }
    var duration: Double { engine.duration > 0 ? engine.duration : (currentTrack?.duration ?? 0) }

    /// 메인 창 제목줄에 흐를 글자
    var marqueeText: String {
        if isResolving { return "불러오는 중…" }
        guard let t = currentTrack, let i = playlist.currentIndex else { return "SoriAmp" }
        var s = "\(i + 1). \(t.displayTitle)"
        if t.source == .radio, let st = streamTitle { s += " — \(st)" }
        if let d = t.duration, d > 0 { s += " (\(TimeFormat.short(d)))" }
        return s
    }

    // MARK: EQ

    private func applyEQ() {
        let headroom = eqHeadroom ? EQPreset(name: "", bands: eqBands).headroomPreamp : 0
        engine.setEQ(enabled: eqOn, preamp: preamp + headroom, bands: eqBands)
        defaults.set(eqBands, forKey: "eqBands")
        defaults.set(preamp, forKey: "preamp")
        defaults.set(eqOn, forKey: "eqOn")
        defaults.set(eqHeadroom, forKey: "eqHeadroom")
        changed()
    }

    func apply(_ preset: EQPreset) {
        eqBands = preset.bands
        preamp = preset.preamp
    }

    var currentPreset: EQPreset { EQPreset(name: "현재", preamp: preamp, bands: eqBands) }

    /// 지금 EQ 값이 이 프리셋과 같은지(프리셋 메뉴의 체크 표시용). 슬라이더를 움직이면 소수점 오차가 생겨 조금 너그럽게 비교함
    func isApplied(_ preset: EQPreset) -> Bool {
        abs(preset.preamp - preamp) < 0.05 && zip(preset.bands, eqBands).allSatisfy { abs($0 - $1) < 0.05 }
    }

    private func savePresets() {
        defaults.set(try? JSONEncoder().encode(userPresets), forKey: "userPresets")
        defaults.set(try? JSONEncoder().encode(autoPresets), forKey: "autoPresets")
    }

    // MARK: 재생

    func play() {
        if engine.hasSource {
            if isPaused || engine.state == .stopped || isPlaying { engine.play() }
        } else if let i = playlist.currentIndex ?? (playlist.isEmpty ? nil : 0) {
            playIndex(i)
            return
        }
        changed()
    }

    func pause() {
        engine.pause()
        changed()
    }

    func stop() {
        engine.stop()
        changed()
    }

    func next() {
        guard let i = playlist.nextIndex(shuffle: shuffle, repeat: true) else { return }
        playIndex(i)
    }

    func previous() {
        guard let i = playlist.previousIndex(shuffle: shuffle, repeat: true) else { return }
        playIndex(i)
    }

    private func trackFinished() {
        if let i = playlist.nextIndex(shuffle: shuffle, repeat: repeatOn) {
            playIndex(i)
        } else {
            engine.stop()
            changed()
        }
    }

    func seek(to t: Double) {
        engine.seek(to: t)
        changed()
    }

    func seek(by delta: Double) {
        guard engine.canSeek else { return }
        seek(to: currentTime + delta)
    }

    /// 재생목록의 i번째 곡을 불러와 재생
    func playIndex(_ i: Int, autoplay: Bool = true, retried: Bool = false) {
        guard playlist.tracks.indices.contains(i) else { return }
        let track = playlist.tracks[i]
        playlist.currentIndex = i
        streamTitle = nil
        resolveToken += 1
        let token = resolveToken
        engine.stop()
        artworkToken += 1
        artwork = nil
        if track.url.isFileURL { loadArtwork { Artwork.forFile(track.url) } }

        if eqAuto, track.url.isFileURL, let p = autoPresets[track.url.path] { apply(p) }

        let ext = track.url.pathExtension.lowercased()
        if track.source == .file && !MetadataLoader.ffmpegOnly.contains(ext) {
            do {
                try engine.loadFile(track.url)
                let size = (try? FileManager.default.attributesOfItem(atPath: track.url.path)[.size] as? Int) ?? 0
                setFormat(kbps: engine.duration > 0 ? Int(Double(size) * 8 / engine.duration / 1000) : 0)
                if autoplay { engine.play() }
            } catch {
                showFlash("열 수 없는 파일: \(track.url.lastPathComponent)", seconds: 3)
                skipAfterFailure(from: i)
            }
            changed()
            return
        }

        isResolving = true
        changed()
        DispatchQueue.global(qos: .userInitiated).async {
            let result: Result<MediaResolver.StreamInfo, Error>
            switch track.source {
            case .youtube: result = Result { try MediaResolver.youtube(track.url) }
            case .radio: result = Result { try MediaResolver.radio(track.url) }
            case .file: result = Result { try MediaResolver.localFile(track.url) }
            }
            DispatchQueue.main.async {
                guard token == self.resolveToken else { return }
                self.isResolving = false
                switch result {
                case .success(let info):
                    var t = track
                    if track.source == .youtube {
                        t.title = t.title ?? info.title
                        t.artist = t.artist ?? info.artist
                    }
                    if track.source == .radio, t.title == nil { t.title = info.title }
                    t.duration = info.duration ?? t.duration
                    self.playlist.update(t)
                    if let thumb = info.thumbnail { self.loadArtwork { Artwork.download(thumb) } }
                    self.engine.loadStream(info.url, sampleRate: info.sampleRate, channels: info.channels,
                                           duration: info.duration, live: track.source == .radio)
                    self.setFormat(kbps: info.bitrateKbps)
                    if autoplay { self.engine.play() }
                case .failure(let e):
                    if track.source == .youtube, !retried {
                        // yt-dlp가 오래돼서 막혔을 수 있으므로 최신 버전을 받아 보고 한 번 더 시도함
                        self.isResolving = true
                        self.showFlash("yt-dlp 업데이트 확인 중…", seconds: 60)
                        ToolUpdater.checkAfterFailure { updated in
                            guard token == self.resolveToken else { return }
                            self.isResolving = false
                            if updated {
                                self.showFlash("yt-dlp를 새 버전으로 바꿔 다시 시도함", seconds: 3)
                                self.playIndex(i, autoplay: autoplay, retried: true)
                            } else {
                                self.showFlash(e.localizedDescription, seconds: 5)
                                self.skipAfterFailure(from: i)
                            }
                            self.changed()
                        }
                        return
                    }
                    self.showFlash(e.localizedDescription, seconds: 5)
                    if track.source != .radio { self.skipAfterFailure(from: i) }
                }
                self.changed()
            }
        }
    }

    private func loadArtwork(_ find: @escaping () -> NSImage?) {
        let token = artworkToken
        DispatchQueue.global(qos: .utility).async {
            let image = find()
            DispatchQueue.main.async {
                guard token == self.artworkToken, let image else { return }
                self.artwork = image
                self.changed()
            }
        }
    }

    private func setFormat(kbps: Int) {
        self.kbps = kbps
        khz = Int((engine.sourceSampleRate / 1000).rounded())
        channels = engine.sourceChannels
    }

    /// 열 수 없는 곡은 잠시 뒤 다음 곡으로 넘어감(목록 전체가 실패하면 멈춤)
    private var failureCount = 0
    private func skipAfterFailure(from i: Int) {
        failureCount += 1
        guard failureCount < playlist.count else { failureCount = 0; return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if let n = self.playlist.nextIndex(shuffle: self.shuffle, repeat: self.repeatOn), n != i {
                self.playIndex(n)
            } else {
                self.failureCount = 0
            }
        }
    }

    /// 재생에 성공하면 실패 횟수를 지움
    func noteHealthyPlayback() {
        if isPlaying && currentTime > 1 { failureCount = 0 }
    }

    // MARK: 재생목록에 넣기

    /// replace면 목록을 바꾸고 첫 곡을 재생, 아니면 뒤에 붙임
    func add(_ urls: [URL], replace: Bool, at index: Int? = nil) {
        let youtube = urls.filter { YouTube.isYouTubeURL($0) }
        let others = urls.filter { !YouTube.isYouTubeURL($0) }
        let tracks = MetadataLoader.expand(others)
        insert(tracks, replace: replace, at: index)
        if !youtube.isEmpty { addYouTube(youtube, replace: replace && tracks.isEmpty) }
    }

    private func insert(_ tracks: [Track], replace: Bool, at index: Int?) {
        guard !tracks.isEmpty else { return }
        if replace {
            engine.unload()
            playlist.replaceAll(tracks)
        } else if let index {
            playlist.insert(tracks, at: index)
        } else {
            playlist.append(tracks)
        }
        loadMetadata(tracks)
        if replace { playIndex(0) }
        changed()
    }

    func addYouTube(_ urls: [URL], replace: Bool) {
        isResolving = true
        showFlash("유튜브 목록을 읽는 중…", seconds: 30)
        DispatchQueue.global(qos: .userInitiated).async {
            var all: [Track] = []
            var failure: String?
            for u in urls {
                do { all += try MediaResolver.youtubeEntries(u) } catch { failure = error.localizedDescription }
            }
            DispatchQueue.main.async {
                self.isResolving = false
                if let failure { self.showFlash(failure, seconds: 5) } else { self.showFlash("유튜브 \(all.count)곡 추가") }
                self.insert(all, replace: replace, at: nil)
                self.changed()
            }
        }
    }

    func addRadio(_ url: URL, name: String?, replace: Bool) {
        let t = Track(url: url, title: name)
        insert([t], replace: replace, at: nil)
    }

    private func loadMetadata(_ tracks: [Track]) {
        let files = tracks.filter { $0.url.isFileURL }
        guard !files.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async {
            var batch: [Track] = []
            func flush() {
                let b = batch
                batch = []
                DispatchQueue.main.async {
                    b.forEach { self.playlist.update($0) }
                    self.changed()
                }
            }
            for t in files {
                batch.append(MetadataLoader.load(t))
                if batch.count >= 25 { flush() }
            }
            flush()
        }
    }

    func refreshMetadata(_ track: Track) {
        playlist.update(MetadataLoader.load(track))
        changed()
    }

    // MARK: 저장·복원

    private var savedPlaylistURL: URL {
        let dir = Self.supportDirectory
        return dir.appendingPathComponent("마지막 재생목록.m3u8")
    }

    static var supportDirectory: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SoriAmp", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func restore() {
        if defaults.object(forKey: "volume") != nil { volume = defaults.double(forKey: "volume") } else { volume = 1 }
        balance = defaults.double(forKey: "balance")
        if let b = defaults.array(forKey: "eqBands") as? [Double], b.count == 10 { eqBands = b }
        preamp = defaults.double(forKey: "preamp")
        if defaults.object(forKey: "eqOn") != nil { eqOn = defaults.bool(forKey: "eqOn") }
        if defaults.object(forKey: "eqHeadroom") != nil { eqHeadroom = defaults.bool(forKey: "eqHeadroom") }
        eqAuto = defaults.bool(forKey: "eqAuto")
        shuffle = defaults.bool(forKey: "shuffle")
        repeatOn = defaults.bool(forKey: "repeat")
        visMode = VisMode(rawValue: defaults.string(forKey: "visMode") ?? "") ?? .spectrum
        showRemaining = defaults.bool(forKey: "showRemaining")
        if defaults.object(forKey: "scrollTitle") != nil { scrollTitle = defaults.bool(forKey: "scrollTitle") }
        if defaults.object(forKey: "visPeaks") != nil { visPeaks = defaults.bool(forKey: "visPeaks") }
        if defaults.object(forKey: "visFalloff") != nil { visFalloff = defaults.double(forKey: "visFalloff") }
        if defaults.object(forKey: "matchDeviceRate") != nil { matchDeviceRate = defaults.bool(forKey: "matchDeviceRate") }
        engine.matchDeviceRate = matchDeviceRate
        if let d = defaults.data(forKey: "userPresets"), let p = try? JSONDecoder().decode([EQPreset].self, from: d) {
            userPresets = p
        }
        if let d = defaults.data(forKey: "autoPresets"),
           let p = try? JSONDecoder().decode([String: EQPreset].self, from: d) {
            autoPresets = p
        }
        theme = ThemeStore.shared.theme(named: defaults.string(forKey: "theme")) ?? .base291

        if let tracks = try? PlaylistFile.read(savedPlaylistURL) {
            playlist.replaceAll(tracks)
            loadMetadata(tracks)
            let idx = defaults.integer(forKey: "currentIndex")
            if playlist.tracks.indices.contains(idx) { playlist.currentIndex = idx }
        }
        applyEQ()
        changed()
    }

    func save() {
        try? PlaylistFile.write(playlist.tracks, to: savedPlaylistURL)
        defaults.set(playlist.currentIndex ?? 0, forKey: "currentIndex")
        defaults.set(theme.name, forKey: "theme")
    }

    func setTheme(_ t: Theme) {
        theme = t
        defaults.set(t.name, forKey: "theme")
    }
}
