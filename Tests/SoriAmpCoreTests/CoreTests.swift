import CoreGraphics
import Foundation
import Testing
@testable import SoriAmpCore

private func tracks(_ n: Int) -> [Track] {
    (0..<n).map { Track(url: URL(fileURLWithPath: "/music/\($0).mp3"), title: "곡\($0)", duration: 60) }
}

@Suite struct PlaylistTests {
    @Test func 다음곡_반복꺼짐이면_끝에서_멈춤() {
        let p = Playlist(tracks: tracks(3))
        p.currentIndex = 2
        #expect(p.nextIndex(shuffle: false, repeat: false) == nil)
        #expect(p.nextIndex(shuffle: false, repeat: true) == 0)
        p.currentIndex = 0
        #expect(p.previousIndex(shuffle: false, repeat: true) == 2)
    }

    @Test func 셔플은_모든곡을_한번씩_재생() {
        let p = Playlist(tracks: tracks(10))
        p.currentIndex = 0
        p.resetShuffle()
        var seen: Set<Int> = [0]
        while let i = p.nextIndex(shuffle: true, repeat: false) {
            #expect(!seen.contains(i))
            seen.insert(i)
            p.currentIndex = i
        }
        #expect(seen.count == 10)
    }

    @Test func 정렬해도_현재곡과_선택이_유지됨() {
        let p = Playlist(tracks: tracks(5))
        let current = p.tracks[3].id
        p.currentID = current
        p.selection = [p.tracks[1].id]
        p.reverse()
        #expect(p.currentTrack?.id == current)
        #expect(p.selectedIndices == [3])
    }

    @Test func 선택한곡_옮기기는_목록끝을_넘지않음() {
        let p = Playlist(tracks: tracks(5))
        p.selection = [p.tracks[0].id, p.tracks[1].id]
        let moved = p.moveSelected(by: 10)
        #expect(moved == 3)
        #expect(p.tracks.map(\.title) == ["곡2", "곡3", "곡4", "곡0", "곡1"])
    }

    @Test func 크롭과_선택삭제() {
        let p = Playlist(tracks: tracks(4))
        p.selection = [p.tracks[1].id, p.tracks[2].id]
        p.crop()
        #expect(p.tracks.map(\.title) == ["곡1", "곡2"])
        p.selection = [p.tracks[0].id]
        p.removeSelected()
        #expect(p.tracks.map(\.title) == ["곡2"])
    }
}

@Suite struct PlaylistFileTests {
    @Test func m3u_읽기_쓰기() {
        let original = [Track(url: URL(fileURLWithPath: "/a/노래.mp3"), title: "노래", duration: 125),
                         Track(url: URL(string: "https://ice1.somafm.com/groovesalad-128-mp3")!, title: "라디오")]
        let text = PlaylistFile.serialize(original, format: .m3u)
        let parsed = PlaylistFile.parse(text, base: URL(fileURLWithPath: "/"), format: .m3u)
        #expect(parsed.map(\.url) == original.map(\.url))
        #expect(parsed[0].duration == 125)
        #expect(parsed[1].source == .radio)
    }

    @Test func pls_상대경로() {
        let text = "[playlist]\nFile1=sub\\b.mp3\nTitle1=비\nLength1=30\nFile2=http://x.com/stream\nNumberOfEntries=2\n"
        let parsed = PlaylistFile.parse(text, base: URL(fileURLWithPath: "/music"), format: .pls)
        #expect(parsed.count == 2)
        #expect(parsed[0].url.path == "/music/sub/b.mp3")
        #expect(parsed[0].title == "비")
    }

    @Test func 유튜브_주소_구분() {
        #expect(YouTube.isYouTubeURL(URL(string: "https://youtu.be/abc")!))
        #expect(YouTube.isPlaylistURL(URL(string: "https://www.youtube.com/playlist?list=PL1")!))
        #expect(!YouTube.isPlaylistURL(URL(string: "https://www.youtube.com/watch?v=a&list=PL1")!))
        #expect(Track(url: URL(string: "https://music.youtube.com/watch?v=a")!).source == .youtube)
    }
}

@Suite struct EQTests {
    @Test func eqf_왕복() {
        let p = EQPreset(name: "테스트", preamp: -3.8, bands: [12, -12, 0, 3.8, 0, 0, 0, 0, 0, 0])
        let back = EQFFile.parse(EQFFile.serialize([p]))
        #expect(back.count == 1)
        #expect(back[0].name == "테스트")
        #expect(abs(back[0].bands[0] - 12) < 0.01)
        #expect(abs(back[0].bands[1] + 12) < 0.01)
        #expect(abs(back[0].preamp + 3.8) < 0.4)
    }

    @Test func 헤드룸은_최대증폭만큼_낮춤() {
        #expect(EQPreset(name: "", bands: [3, 6, -2]).headroomPreamp == -6)
        #expect(EQPreset.flat.headroomPreamp == 0)
    }
}

@Suite struct ID3Tests {
    private func tempMP3(_ bytes: [UInt8]) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp3")
        try Data(bytes).write(to: url)
        return url
    }

    @Test func 태그쓰고_다시읽기_한글() throws {
        let audio: [UInt8] = [0xFF, 0xFB, 0x90, 0x00] + [UInt8](repeating: 0x11, count: 400)
        let url = try tempMP3(audio)
        var info = TagInfo()
        info.title = "소리 테스트"
        info.artist = "아티스트"
        info.album = "앨범"
        info.year = "2001"
        info.comment = "메모"
        info.track = "7"
        try ID3.write(info, to: url)
        let back = ID3.read(url: url)
        #expect(back?.title == "소리 테스트")
        #expect(back?.artist == "아티스트")
        #expect(back?.comment == "메모")
        #expect(back?.track == "7")
        // 오디오 데이터는 그대로 남아야 함
        let data = try Data(contentsOf: url)
        #expect(Array(data.suffix(audio.count)) == audio)
    }

    @Test func 앨범그림_프레임은_보존() throws {
        // APIC 프레임 하나만 있는 2.3 태그
        let apic: [UInt8] = [0, 0x69, 0x6D, 0x61, 0x67, 0x65, 0x2F, 0x6A, 0x70, 0x67, 0, 3, 0, 1, 2, 3]
        var frame = Array("APIC".utf8) + ID3.toBE32(apic.count) + [0, 0] + apic
        frame += [UInt8](repeating: 0, count: 10)
        let tag: [UInt8] = [0x49, 0x44, 0x33, 3, 0, 0] + ID3.toSyncsafe(frame.count) + frame
        let url = try tempMP3(tag + [0xFF, 0xFB, 0x90, 0x00])
        var info = TagInfo()
        info.title = "새 제목"
        try ID3.write(info, to: url)
        let parsed = ID3.readV2(try Data(contentsOf: url))
        #expect(parsed?.frames.contains { $0.id == "APIC" && $0.content == apic } == true)
        #expect(parsed?.info.title == "새 제목")
    }

    @Test func v1_CP949_한글() throws {
        var v1 = [UInt8](repeating: 0, count: 128)
        v1[0] = 0x54; v1[1] = 0x41; v1[2] = 0x47
        let name = Array("가요".data(using: TextDecoding.cp949)!)
        for (i, c) in name.enumerated() { v1[3 + i] = c }
        v1[127] = 13
        let info = ID3.readV1(Data(v1))
        #expect(info?.title == "가요")
        #expect(info?.genre == "Pop")
    }
}

@Suite struct SnapTests {
    @Test func 가까운_가장자리에_붙음() {
        let target = CGRect(x: 0, y: 0, width: 100, height: 50)
        let moving = CGRect(x: 105, y: 3, width: 100, height: 50)
        let d = Snap.offset(for: moving, targets: [target], bounds: [], threshold: 10)
        #expect(d.width == -5)
        #expect(d.height == -3)
    }

    @Test func 붙어있는_창_묶음() {
        let rects = [CGRect(x: 0, y: 100, width: 100, height: 50),
                     CGRect(x: 0, y: 50, width: 100, height: 50),
                     CGRect(x: 0, y: 0, width: 100, height: 50),
                     CGRect(x: 500, y: 0, width: 100, height: 50)]
        #expect(Snap.connected(from: 0, rects: rects) == [0, 1, 2])
    }
}

@Suite struct ThemeTests {
    @Test func 내장테마_10개_시각화색_24개() {
        #expect(Theme.builtIns.count == 10)
        #expect(Theme.builtIns.allSatisfy { $0.vis.count == 24 })
    }

    @Test func pledit와_viscolor로_테마만들기() {
        let pledit = "[Text]\nNormal=#112233\nCurrent=#FFFFFF\nNormalBG=#000000\nSelectedBG=#0000C6\n"
        let vis = "1,2,3, // a\n4,5,6\n"
        let t = WinampSkinColors.theme(named: "x", base: .base291, pledit: pledit, viscolor: vis)
        #expect(t.listText == RGB(hex: "#112233"))
        #expect(t.vis.count == 24)
        #expect(t.vis[1] == RGB(r255: 4, g255: 5, b255: 6))
        #expect(t.vis[2] == Theme.base291.vis[2])
    }

    @Test func 시간표시() {
        #expect(TimeFormat.short(125) == "2:05")
        #expect(TimeFormat.long(3725) == "1:02:05")
        #expect(TimeFormat.clock(65) == "01:05")
    }
}

@Suite struct SpectrumTests {
    @Test func 사인파는_해당대역이_가장큼() {
        let sr = 44100.0
        let samples = (0..<1024).map { Float(sin(2 * Double.pi * 1000 * Double($0) / sr)) * 0.5 }
        let bands = SpectrumAnalyzer().bands(samples, count: 19, sampleRate: sr)
        let peak = bands.indices.max { bands[$0] < bands[$1] }!
        let f0 = 50 * pow(16000.0 / 50, Double(peak) / 19)
        let f1 = 50 * pow(16000.0 / 50, Double(peak + 1) / 19)
        #expect(f0 <= 1100 && f1 >= 900)
    }
}

@Suite struct ChecksumTests {
    @Test func picksHashForNamedFile() {
        let a = String(repeating: "a", count: 64), b = String(repeating: "B", count: 64)
        let sums = "\(a)  yt-dlp\n\(b)  yt-dlp_macos\n"
        #expect(Checksum.expected(in: sums, for: "yt-dlp_macos") == b.lowercased())
        #expect(Checksum.expected(in: "\(a) *deno.zip", for: "deno.zip") == a)
        #expect(Checksum.expected(in: sums, for: "없는파일") == nil)
    }
}

@Suite struct AppVersionTests {
    @Test func comparesVersions() {
        #expect(AppVersion.isNewer("v0.2.0", than: "0.1.9"))
        #expect(AppVersion.isNewer("0.10.0", than: "0.9.9"))
        #expect(!AppVersion.isNewer("v0.2", than: "0.2.0"))
        #expect(!AppVersion.isNewer("0.1.0", than: "0.1.1"))
    }
}
