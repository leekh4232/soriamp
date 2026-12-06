import Foundation

/// 음량 평준화(ReplayGain). 태그에 적힌 값만 쓰고 곡을 따로 분석하지는 않음
public enum ReplayGain {
    public enum Mode: String, CaseIterable {
        case off
        case track
        case album
    }

    public struct Values: Equatable {
        public var trackGain: Double?
        public var albumGain: Double?

        public init(trackGain: Double? = nil, albumGain: Double? = nil) {
            self.trackGain = trackGain
            self.albumGain = albumGain
        }

        public var isEmpty: Bool { trackGain == nil && albumGain == nil }
    }

    /// "-6.54 dB", "+1.2 dB", "−3,1 dB" 같은 값
    public static func parseGain(_ s: String) -> Double? {
        var t = s.trimmingCharacters(in: .whitespaces).lowercased()
        t = t.replacingOccurrences(of: "\u{2212}", with: "-").replacingOccurrences(of: ",", with: ".")
        if t.hasSuffix("db") { t = String(t.dropLast(2)).trimmingCharacters(in: .whitespaces) }
        guard let v = Double(t), v.isFinite, abs(v) < 60 else { return nil }
        return v
    }

    /// 태그 이름·값 목록에서 찾음. 이름은 대소문자를 가리지 않음
    public static func values(from tags: [String: String]) -> Values {
        var v = Values()
        for (k, value) in tags {
            switch k.lowercased() {
            case "replaygain_track_gain": v.trackGain = parseGain(value)
            case "replaygain_album_gain": v.albumGain = parseGain(value)
            default: break
            }
        }
        return v
    }

    /// 볼륨에 곱할 값. 음량을 줄이는 쪽으로만 적용해 클리핑이 생기지 않게 함
    /// 앨범 값이 없으면 곡 값, 곡 값이 없으면 앨범 값을 씀
    public static func factor(_ v: Values, mode: Mode) -> Double {
        let gain: Double?
        switch mode {
        case .off: return 1
        case .track: gain = v.trackGain ?? v.albumGain
        case .album: gain = v.albumGain ?? v.trackGain
        }
        guard let g = gain else { return 1 }
        return pow(10, min(0, g) / 20)
    }
}
