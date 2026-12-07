import Foundation

/// 가사 한 줄. 시간이 없으면(일반 가사) time은 nil
public struct LyricLine: Equatable {
    public var time: Double?
    public var text: String

    public init(time: Double?, text: String) {
        self.time = time
        self.text = text
    }
}

public struct Lyrics: Equatable {
    public var lines: [LyricLine]

    public init(lines: [LyricLine]) { self.lines = lines }

    /// 시간에 맞춰 넘어가는 가사인지
    public var isSynced: Bool { lines.contains { $0.time != nil } }

    /// LRC 형식이면 시간을 읽고, 아니면 줄마다 나눈 일반 가사로 봄
    /// [mm:ss.xx] 여러 개가 한 줄에 붙은 경우와 [offset:+/-ms] 태그를 처리함
    public static func parse(_ text: String) -> Lyrics {
        let raw = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            .components(separatedBy: "\n")
        var offset = 0.0
        var timed: [LyricLine] = []
        var plain: [LyricLine] = []
        for line in raw {
            var rest = Substring(line.trimmingCharacters(in: .whitespaces))
            var times: [Double] = []
            var isTag = false
            while rest.hasPrefix("["), let close = rest.firstIndex(of: "]") {
                let inner = rest[rest.index(after: rest.startIndex)..<close]
                if let t = timestamp(inner) {
                    times.append(t)
                } else if inner.lowercased().hasPrefix("offset:") {
                    offset = (Double(inner.dropFirst(7).trimmingCharacters(in: .whitespaces)) ?? 0) / 1000
                    isTag = true
                } else if inner.contains(":") {
                    isTag = true  // [ar:가수] 같은 정보 태그는 가사가 아님
                } else {
                    break
                }
                rest = rest[rest.index(after: close)...]
            }
            let body = rest.trimmingCharacters(in: .whitespaces)
            if !times.isEmpty {
                timed += times.map { LyricLine(time: $0, text: body) }
            } else if !isTag {
                plain.append(LyricLine(time: nil, text: body))
            }
        }
        if timed.isEmpty {
            // 앞뒤 빈 줄은 버림
            while plain.first?.text.isEmpty == true { plain.removeFirst() }
            while plain.last?.text.isEmpty == true { plain.removeLast() }
            return Lyrics(lines: plain)
        }
        // offset이 양수면 가사를 앞당김(LRC 관례)
        let shifted = timed.map { LyricLine(time: max(0, ($0.time ?? 0) - offset), text: $0.text) }
        return Lyrics(lines: shifted.enumerated().sorted {
            ($0.element.time ?? 0, $0.offset) < ($1.element.time ?? 0, $1.offset)
        }.map(\.element))
    }

    /// "mm:ss", "mm:ss.xx", "mm:ss:xx"
    static func timestamp(_ s: Substring) -> Double? {
        let parts = s.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2 || parts.count == 3, let m = Int(parts[0]), m >= 0 else { return nil }
        let secText = parts.count == 3 ? "\(parts[1]).\(parts[2])" : String(parts[1])
        guard let sec = Double(secText), sec >= 0, sec < 60, secText.first?.isNumber == true else { return nil }
        return Double(m) * 60 + sec
    }

    /// t초에 불러야 할 줄의 번호. 첫 줄 전이거나 일반 가사면 nil
    public func index(at t: Double) -> Int? {
        guard isSynced else { return nil }
        var found: Int?
        for (i, l) in lines.enumerated() {
            guard let lt = l.time else { continue }
            if lt <= t + 0.05 { found = i } else { break }
        }
        return found
    }
}
