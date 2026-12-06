import Foundation

/// 클래식 스킨(.wsz)에서 색 정보만 읽어 테마로 바꿈. 그림(BMP)은 쓰지 않음
public enum WinampSkinColors {
    /// pledit.txt의 [Text] 구역. 키는 소문자로 바꿔 돌려줌
    public static func parsePledit(_ text: String) -> [String: RGB] {
        var result: [String: RGB] = [:]
        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            guard !line.hasPrefix("["), let eq = line.firstIndex(of: "=") else { continue }
            let key = line[..<eq].trimmingCharacters(in: .whitespaces).lowercased()
            let value = line[line.index(after: eq)...].trimmingCharacters(in: .whitespaces)
            if let c = RGB(hex: value) { result[key] = c }
        }
        return result
    }

    /// viscolor.txt: 한 줄에 "r,g,b, // 설명" 형식으로 24색
    public static func parseViscolor(_ text: String) -> [RGB] {
        var colors: [RGB] = []
        for raw in text.components(separatedBy: .newlines) {
            let body = raw.components(separatedBy: "//")[0]
            let nums = body.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
            guard nums.count >= 3 else { continue }
            colors.append(RGB(r255: nums[0], g255: nums[1], b255: nums[2]))
            if colors.count == 24 { break }
        }
        return colors
    }

    public static func theme(named name: String, base: Theme, pledit: String?, viscolor: String?) -> Theme {
        var t = base
        t.name = name
        t.inspiredBy = name
        if let pledit {
            let c = parsePledit(pledit)
            if let v = c["normal"] { t.listText = v; t.displayText = v; t.accent = v }
            if let v = c["current"] { t.listCurrent = v }
            if let v = c["normalbg"] { t.listBackground = v; t.display = v }
            if let v = c["selectedbg"] { t.listSelected = v }
            t.displayDim = t.displayText.mixed(with: t.display, 0.75)
        }
        if let viscolor {
            // 24색을 다 적지 않은 스킨도 있어서 모자란 색은 기본 테마의 색으로 채움
            let v = parseViscolor(viscolor)
            if v.count >= 2 { t.vis = v + base.vis.dropFirst(v.count) }
        }
        return t
    }
}
