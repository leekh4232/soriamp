import CryptoKit
import Foundation

/// Last.fm 기록 규칙과 요청 서명
public enum Scrobble {
    /// Last.fm 규칙: 30초보다 긴 곡을 절반 또는 4분 가운데 먼저 오는 만큼 들었을 때 기록함
    public static func threshold(duration: Double) -> Double? {
        guard duration > 30 else { return nil }
        return min(duration / 2, 240)
    }

    public static func shouldScrobble(duration: Double, played: Double) -> Bool {
        guard let t = threshold(duration: duration) else { return false }
        return played >= t
    }

    /// api_sig: 이름순으로 이름과 값을 이어 붙이고 비밀값을 더한 MD5. format·callback은 빼야 함
    public static func signature(_ params: [String: String], secret: String) -> String {
        let joined = params.filter { $0.key != "format" && $0.key != "callback" }
            .sorted { $0.key < $1.key }
            .map { $0.key + $0.value }
            .joined() + secret
        return Insecure.MD5.hash(data: Data(joined.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// 폼 본문(application/x-www-form-urlencoded)
    public static func formBody(_ params: [String: String]) -> Data {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        let s = params.sorted { $0.key < $1.key }.map { k, v in
            (k.addingPercentEncoding(withAllowedCharacters: allowed) ?? k) + "="
                + (v.addingPercentEncoding(withAllowedCharacters: allowed) ?? v)
        }.joined(separator: "&")
        return Data(s.utf8)
    }
}
