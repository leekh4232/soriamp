import Foundation

public enum AppVersion {
    /// "v0.2.10" → [0, 2, 10]. 숫자가 아닌 꼬리(-beta 등)는 버림
    public static func parts(_ s: String) -> [Int] {
        let trimmed = s.hasPrefix("v") || s.hasPrefix("V") ? String(s.dropFirst()) : s
        return trimmed.split(separator: ".").map { p in Int(p.prefix { $0.isNumber }) ?? 0 }
    }

    /// a가 b보다 새 버전인지(0.2 와 0.2.0 은 같음)
    public static func isNewer(_ a: String, than b: String) -> Bool {
        var x = parts(a), y = parts(b)
        let n = max(x.count, y.count)
        x += Array(repeating: 0, count: n - x.count)
        y += Array(repeating: 0, count: n - y.count)
        return y.lexicographicallyPrecedes(x)
    }
}
