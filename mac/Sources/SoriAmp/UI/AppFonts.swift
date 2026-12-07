import AppKit
import CoreText

/// 화면 글꼴: 앱에 넣은 Pretendard(SIL OFL). 찾지 못하면 macOS 기본 한글 글꼴인 Apple SD Gothic Neo
enum AppFonts {
    private static var registered = false

    /// 앱 번들(Contents/Resources/Fonts) 또는 개발 중에는 저장소의 Resources/Fonts에서 글꼴을 등록함
    static func register() {
        guard !registered else { return }
        registered = true
        let repoFonts = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()  // mac 폴더 밖, 두 플랫폼이 함께 쓰는 저장소의 Resources/Fonts
            .appendingPathComponent("Resources/Fonts")
        let dirs = [Bundle.main.resourceURL?.appendingPathComponent("Fonts"), repoFonts].compactMap { $0 }
        for dir in dirs {
            let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
            let fonts = files.filter { ["otf", "ttf"].contains($0.pathExtension.lowercased()) }
            guard !fonts.isEmpty else { continue }
            CTFontManagerRegisterFontURLs(fonts as CFArray, .process, true, nil)
            return
        }
    }

    private static func name(_ weight: NSFont.Weight) -> (String, String) {
        switch weight {
        case .bold, .heavy, .black: return ("Pretendard-Bold", "AppleSDGothicNeo-Bold")
        case .semibold: return ("Pretendard-SemiBold", "AppleSDGothicNeo-SemiBold")
        case .medium: return ("Pretendard-Medium", "AppleSDGothicNeo-Medium")
        default: return ("Pretendard-Regular", "AppleSDGothicNeo-Regular")
        }
    }

    private static var cache: [String: NSFont] = [:]

    /// mono이면 숫자 폭을 같게 함(시계·재생 시간이 흔들리지 않게)
    static func font(_ size: CGFloat, weight: NSFont.Weight, mono: Bool) -> NSFont {
        let key = "\(size)-\(weight.rawValue)-\(mono)"
        if let f = cache[key] { return f }
        let (primary, fallback) = name(weight)
        var f = NSFont(name: primary, size: size) ?? NSFont(name: fallback, size: size)
            ?? NSFont.systemFont(ofSize: size, weight: weight)
        if mono {
            let desc = f.fontDescriptor.addingAttributes([
                .featureSettings: [[NSFontDescriptor.FeatureKey.typeIdentifier: kNumberSpacingType,
                                    NSFontDescriptor.FeatureKey.selectorIdentifier: kMonospacedNumbersSelector]],
            ])
            f = NSFont(descriptor: desc, size: size) ?? f
        }
        if cache.count > 400 { cache.removeAll() }
        cache[key] = f
        return f
    }
}
