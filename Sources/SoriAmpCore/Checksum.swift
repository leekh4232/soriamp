import Foundation

public enum Checksum {
    /// "해시  파일이름" 줄에서 그 파일의 SHA-256 해시를 꺼냄. 한 줄짜리 체크섬 파일도 같은 형식
    public static func expected(in sums: String, for name: String) -> String? {
        for line in sums.split(whereSeparator: \.isNewline) {
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
            guard parts.count >= 2, var file = parts.last else { continue }
            if file.hasPrefix("*") { file.removeFirst() }
            if file == name, parts[0].count == 64 { return parts[0].lowercased() }
        }
        return nil
    }
}
