import Foundation

/// 화면 전체의 색 구성. 모든 그림은 코드로 그리므로 테마는 색만 가짐
/// 내장 테마는 BuiltInThemes.swift에 있음
public struct Theme: Codable, Equatable {
    public var name: String
    /// 색을 가져온 원본 스킨 이름. 사용자가 가져온 스킨이면 파일 이름
    public var inspiredBy: String?
    public var body: RGB            // 창 바탕
    public var bodyLight: RGB       // 입체 테두리의 밝은 쪽
    public var bodyDark: RGB        // 입체 테두리의 어두운 쪽
    public var titleActive: RGB
    public var titleInactive: RGB
    public var titleText: RGB
    public var display: RGB         // LCD 바탕
    public var displayText: RGB
    public var displayDim: RGB      // 꺼진 표시등 글자
    public var button: RGB
    public var buttonText: RGB
    public var accent: RGB          // 켜진 표시등, 슬라이더 손잡이 강조
    public var listText: RGB
    public var listCurrent: RGB
    public var listBackground: RGB
    public var listSelected: RGB
    /// Winamp viscolor.txt와 같은 순서의 24색
    /// 0 바탕, 1 점무늬, 2~17 스펙트럼(위→아래), 18~22 오실로스코프, 23 피크
    public var vis: [RGB]
}
