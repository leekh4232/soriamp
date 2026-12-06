import Foundation

/// 0~1 범위의 sRGB 색. JSON에는 "#RRGGBB" 문자열로 저장함
public struct RGB: Equatable, Codable {
    public var r: Double
    public var g: Double
    public var b: Double

    public init(_ r: Double, _ g: Double, _ b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }

    public init(r255: Int, g255: Int, b255: Int) {
        self.init(Double(r255) / 255, Double(g255) / 255, Double(b255) / 255)
    }

    public init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = UInt32(s, radix: 16) else { return nil }
        self.init(r255: Int((v >> 16) & 0xFF), g255: Int((v >> 8) & 0xFF), b255: Int(v & 0xFF))
    }

    public var hex: String {
        String(format: "#%02X%02X%02X", Self.byte(r), Self.byte(g), Self.byte(b))
    }

    /// t=0이면 자기 자신, t=1이면 other
    public func mixed(with other: RGB, _ t: Double) -> RGB {
        RGB(r + (other.r - r) * t, g + (other.g - g) * t, b + (other.b - b) * t)
    }

    public init(from decoder: Decoder) throws {
        let s = try decoder.singleValueContainer().decode(String.self)
        guard let v = RGB(hex: s) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "잘못된 색: \(s)"))
        }
        self = v
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(hex)
    }

    private static func byte(_ v: Double) -> Int {
        max(0, min(255, Int((v * 255).rounded())))
    }
}
