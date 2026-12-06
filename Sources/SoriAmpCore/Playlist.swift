import Foundation

public struct Track: Codable, Equatable, Identifiable {
    public let id: UUID
    public var url: URL
    public var title: String?
    public var artist: String?
    public var album: String?
    public var duration: Double?

    public init(url: URL, title: String? = nil, artist: String? = nil, album: String? = nil, duration: Double? = nil) {
        self.id = UUID()
        self.url = url
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
    }

    public enum Source: Equatable {
        case file
        case youtube
        case radio
    }

    public var source: Source {
        if url.isFileURL { return .file }
        return YouTube.isYouTubeURL(url) ? .youtube : .radio
    }

    public var fileName: String {
        url.isFileURL ? url.deletingPathExtension().lastPathComponent : url.absoluteString
    }

    public var displayTitle: String {
        if let t = title, !t.isEmpty {
            if let a = artist, !a.isEmpty { return "\(a) - \(t)" }
            return t
        }
        return fileName
    }
}

/// 재생목록. 현재 곡과 선택은 위치가 아니라 id로 기억해서 정렬·삭제 뒤에도 유지됨
public final class Playlist {
    public private(set) var tracks: [Track] = []
    public var selection: Set<UUID> = []
    public var currentID: UUID?
    private var shuffleOrder: [UUID] = []

    public init(tracks: [Track] = []) {
        self.tracks = tracks
    }

    public var count: Int { tracks.count }
    public var isEmpty: Bool { tracks.isEmpty }

    public var currentIndex: Int? {
        get { currentID.flatMap { index(of: $0) } }
        set { currentID = newValue.flatMap { tracks.indices.contains($0) ? tracks[$0].id : nil } }
    }

    public var currentTrack: Track? { currentIndex.map { tracks[$0] } }

    public func index(of id: UUID) -> Int? { tracks.firstIndex { $0.id == id } }

    public func isSelected(_ i: Int) -> Bool { tracks.indices.contains(i) && selection.contains(tracks[i].id) }

    public var selectedIndices: [Int] { tracks.indices.filter { selection.contains(tracks[$0].id) } }

    // MARK: 추가·삭제

    public func append(_ new: [Track]) { tracks.append(contentsOf: new) }

    public func insert(_ new: [Track], at i: Int) {
        tracks.insert(contentsOf: new, at: max(0, min(i, tracks.count)))
    }

    public func replaceAll(_ new: [Track]) {
        tracks = new
        selection = []
        currentID = nil
    }

    public func update(_ track: Track) {
        if let i = index(of: track.id) { tracks[i] = track }
    }

    public func removeSelected() {
        tracks.removeAll { selection.contains($0.id) }
        selection = []
        dropMissingCurrent()
    }

    /// 선택한 곡만 남김
    public func crop() {
        tracks = tracks.filter { selection.contains($0.id) }
        dropMissingCurrent()
    }

    public func removeAll() {
        replaceAll([])
    }

    /// 파일이 사라진 항목을 지우고 지운 개수를 돌려줌
    @discardableResult
    public func removeDead(exists: (URL) -> Bool) -> Int {
        let before = tracks.count
        tracks.removeAll { !exists($0.url) }
        selection = selection.filter { id in tracks.contains { $0.id == id } }
        dropMissingCurrent()
        return before - tracks.count
    }

    private func dropMissingCurrent() {
        if let id = currentID, index(of: id) == nil { currentID = nil }
    }

    // MARK: 선택

    public func selectAll() { selection = Set(tracks.map(\.id)) }
    public func selectNone() { selection = [] }
    public func invertSelection() { selection = Set(tracks.map(\.id)).subtracting(selection) }

    // MARK: 정렬·순서

    public func sortByTitle() {
        tracks.sort { $0.displayTitle.localizedStandardCompare($1.displayTitle) == .orderedAscending }
    }

    public func sortByFileName() {
        tracks.sort { $0.url.lastPathComponent.localizedStandardCompare($1.url.lastPathComponent) == .orderedAscending }
    }

    public func sortByPath() {
        tracks.sort { $0.url.path.localizedStandardCompare($1.url.path) == .orderedAscending }
    }

    public func reverse() { tracks.reverse() }

    public func randomize() { tracks.shuffle() }

    /// 선택한 곡들을 offset 칸만큼 옮김. 목록 끝을 넘지 않게 offset을 줄이고 실제로 옮긴 칸 수를 돌려줌
    @discardableResult
    public func moveSelected(by offset: Int) -> Int {
        let sel = selectedIndices
        guard let first = sel.first, let last = sel.last, offset != 0 else { return 0 }
        let clamped = max(-first, min(offset, tracks.count - 1 - last))
        guard clamped != 0 else { return 0 }
        var result = [Track?](repeating: nil, count: tracks.count)
        for i in sel { result[i + clamped] = tracks[i] }
        var rest = tracks.indices.filter { !selection.contains(tracks[$0].id) }.map { tracks[$0] }.makeIterator()
        for i in result.indices where result[i] == nil { result[i] = rest.next() }
        tracks = result.compactMap { $0 }
        return clamped
    }

    // MARK: 재생 시간

    public var totalDuration: Double { tracks.reduce(0) { $0 + ($1.duration ?? 0) } }

    public var selectedDuration: Double {
        tracks.reduce(0) { $0 + (selection.contains($1.id) ? ($1.duration ?? 0) : 0) }
    }

    // MARK: 다음·이전 곡

    public func nextIndex(shuffle: Bool, repeat repeatOn: Bool) -> Int? {
        guard !tracks.isEmpty else { return nil }
        if shuffle {
            ensureShuffleOrder()
            let pos = currentID.flatMap { shuffleOrder.firstIndex(of: $0) } ?? -1
            if pos + 1 < shuffleOrder.count { return index(of: shuffleOrder[pos + 1]) }
            guard repeatOn else { return nil }
            regenerateShuffle(avoidingFirst: currentID)
            return index(of: shuffleOrder[0])
        }
        guard let i = currentIndex else { return 0 }
        if i + 1 < tracks.count { return i + 1 }
        return repeatOn ? 0 : nil
    }

    public func previousIndex(shuffle: Bool, repeat repeatOn: Bool) -> Int? {
        guard !tracks.isEmpty else { return nil }
        if shuffle {
            ensureShuffleOrder()
            let pos = currentID.flatMap { shuffleOrder.firstIndex(of: $0) } ?? 0
            if pos - 1 >= 0 { return index(of: shuffleOrder[pos - 1]) }
            return repeatOn ? index(of: shuffleOrder[shuffleOrder.count - 1]) : nil
        }
        guard let i = currentIndex else { return 0 }
        if i - 1 >= 0 { return i - 1 }
        return repeatOn ? tracks.count - 1 : nil
    }

    /// 셔플을 새로 켤 때 부름. 현재 곡을 맨 앞에 두고 나머지를 섞음
    public func resetShuffle() {
        shuffleOrder = []
        ensureShuffleOrder()
    }

    private func ensureShuffleOrder() {
        if shuffleOrder.count == tracks.count, Set(shuffleOrder) == Set(tracks.map(\.id)) { return }
        var ids = tracks.map(\.id).shuffled()
        if let c = currentID, let p = ids.firstIndex(of: c) {
            ids.remove(at: p)
            ids.insert(c, at: 0)
        }
        shuffleOrder = ids
    }

    private func regenerateShuffle(avoidingFirst id: UUID?) {
        var ids = tracks.map(\.id).shuffled()
        if ids.count > 1, let id, ids[0] == id { ids.swapAt(0, 1) }
        shuffleOrder = ids
    }
}
