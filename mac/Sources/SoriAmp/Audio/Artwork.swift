import AppKit
import AVFoundation

/// 앨범 아트 찾기. 백그라운드 스레드에서 부름
enum Artwork {
    /// 로컬 파일: 태그에 든 그림, 없으면 같은 폴더의 cover·folder·front 그림
    static func forFile(_ url: URL) -> NSImage? {
        if let image = embedded(url) { return image }
        let dir = url.deletingLastPathComponent()
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        let names = ["cover", "folder", "front", "album", "albumart"]
        let pick = files.first { f in
            ["jpg", "jpeg", "png", "webp"].contains(f.pathExtension.lowercased())
                && names.contains(f.deletingPathExtension().lastPathComponent.lowercased())
        }
        return pick.flatMap { NSImage(contentsOf: $0) }
    }

    /// 인터넷 그림(유튜브 썸네일 등)
    static func download(_ url: URL) -> NSImage? {
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue("SoriAmp/1.0", forHTTPHeaderField: "User-Agent")
        var image: NSImage?
        let sem = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: req) { data, _, _ in
            image = data.flatMap { NSImage(data: $0) }
            sem.signal()
        }.resume()
        sem.wait()
        return image
    }

    /// mp3(APIC)·m4a·flac 태그 안의 그림
    private static func embedded(_ url: URL) -> NSImage? {
        let sem = DispatchSemaphore(value: 0)
        var data: Data?
        Task.detached {
            let asset = AVURLAsset(url: url)
            if let items = try? await asset.load(.metadata) {
                let art = AVMetadataItem.metadataItems(from: items, filteredByIdentifier: .commonIdentifierArtwork)
                for item in art {
                    if let d = try? await item.load(.dataValue) { data = d; break }
                }
            }
            sem.signal()
        }
        sem.wait()
        return data.flatMap { NSImage(data: $0) }
    }
}
