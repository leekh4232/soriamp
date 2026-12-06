import Foundation

/// 10밴드 EQ 설정. 값은 dB(-12 ~ +12)
public struct EQPreset: Codable, Equatable {
    public static let frequencies: [Double] = [60, 170, 310, 600, 1000, 3000, 6000, 12000, 14000, 16000]
    public static let labels = ["60", "170", "310", "600", "1K", "3K", "6K", "12K", "14K", "16K"]
    public static let range: ClosedRange<Double> = -12...12

    public var name: String
    public var preamp: Double
    public var bands: [Double]

    public init(name: String, preamp: Double = 0, bands: [Double]) {
        self.name = name
        self.preamp = preamp
        self.bands = Array((bands + Array(repeating: 0, count: 10)).prefix(10))
    }

    public static let flat = EQPreset(name: "평탄", bands: Array(repeating: 0, count: 10))

    public static let builtIns: [EQPreset] = [
        EQPreset(name: "Classical", bands: [0, 0, 0, 0, 0, 0, -7.2, -7.2, -7.2, -9.6]),
        EQPreset(name: "Club", bands: [0, 0, 8, 5.6, 5.6, 5.6, 3.2, 0, 0, 0]),
        EQPreset(name: "Dance", bands: [9.6, 7.2, 2.4, 0, 0, -5.6, -7.2, -7.2, 0, 0]),
        EQPreset(name: "Full Bass", bands: [-8, 9.6, 9.6, 5.6, 1.6, -4, -8, -10.4, -11.2, -11.2]),
        EQPreset(name: "Full Bass & Treble", bands: [7.2, 5.6, 0, -7.2, -4.8, 1.6, 8, 11.2, 12, 12]),
        EQPreset(name: "Full Treble", bands: [-9.6, -9.6, -9.6, -4, 2.4, 11.2, 12, 12, 12, 12]),
        EQPreset(name: "Laptop Speakers / Headphone", bands: [4.8, 11.2, 5.6, -3.2, -2.4, 1.6, 4.8, 9.6, 12, 12]),
        EQPreset(name: "Large Hall", bands: [10.4, 10.4, 5.6, 5.6, 0, -4.8, -4.8, -4.8, 0, 0]),
        EQPreset(name: "Live", bands: [-4.8, 0, 4, 5.6, 5.6, 5.6, 4, 2.4, 2.4, 2.4]),
        EQPreset(name: "Party", bands: [7.2, 7.2, 0, 0, 0, 0, 0, 0, 7.2, 7.2]),
        EQPreset(name: "Pop", bands: [-1.6, 4.8, 7.2, 8, 5.6, 0, -2.4, -2.4, -1.6, -1.6]),
        EQPreset(name: "Reggae", bands: [0, 0, 0, -5.6, 0, 6.4, 6.4, 0, 0, 0]),
        EQPreset(name: "Rock", bands: [8, 4.8, -5.6, -8, -3.2, 4, 8.8, 11.2, 11.2, 11.2]),
        EQPreset(name: "Ska", bands: [-2.4, -4.8, -4, 0, 4, 5.6, 8.8, 9.6, 11.2, 9.6]),
        EQPreset(name: "Soft", bands: [4.8, 1.6, 0, -2.4, 0, 4, 8, 9.6, 11.2, 12]),
        EQPreset(name: "Soft Rock", bands: [4, 4, 2.4, 0, -4, -5.6, -3.2, 0, 2.4, 8.8]),
        EQPreset(name: "Techno", bands: [8, 5.6, 0, -5.6, -4.8, 0, 8, 9.6, 9.6, 8.8]),
    ]

    /// 가장 많이 올린 밴드만큼 전체를 낮추면 EQ 때문에 소리가 찌그러지지 않음
    public var headroomPreamp: Double {
        -max(0, bands.max() ?? 0)
    }
}

/// Winamp .eqf / winamp.q1 파일 형식
/// 값 0~63에서 0이 +12dB, 63이 -12dB
public enum EQFFile {
    static let header = Array("Winamp EQ library file v1.1".utf8) + [0x1A] + Array("!--".utf8)
    static let nameLength = 257

    public static func dB(fromByte v: UInt8) -> Double {
        12 - Double(min(v, 63)) * 24 / 63
    }

    public static func byte(fromDB db: Double) -> UInt8 {
        UInt8(max(0, min(63, ((12 - db) * 63 / 24).rounded())))
    }

    public static func parse(_ data: Data) -> [EQPreset] {
        let b = [UInt8](data)
        guard b.count >= header.count, Array(b[0..<header.count]) == header else { return [] }
        var pos = header.count
        var result: [EQPreset] = []
        while pos + nameLength + 11 <= b.count {
            let nameBytes = b[pos..<(pos + nameLength)]
            let name = TextDecoding.decodeLegacy(Array(nameBytes))
            pos += nameLength
            let bands = b[pos..<(pos + 10)].map { dB(fromByte: $0) }
            let preamp = dB(fromByte: b[pos + 10])
            pos += 11
            result.append(EQPreset(name: name.isEmpty ? "이름 없음" : name, preamp: preamp, bands: bands))
        }
        return result
    }

    public static func serialize(_ presets: [EQPreset]) -> Data {
        var b = header
        for p in presets {
            var name = Array(p.name.data(using: TextDecoding.cp949, allowLossyConversion: true) ?? Data()).prefix(nameLength - 1)
            name += Array(repeating: 0, count: nameLength - name.count)
            b += name
            b += p.bands.map { byte(fromDB: $0) }
            b.append(byte(fromDB: p.preamp))
        }
        return Data(b)
    }
}
