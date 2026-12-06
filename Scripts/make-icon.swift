// 앱 아이콘(AppIcon.icns)을 코드로 그림. 사용법: swift Scripts/make-icon.swift <출력.iconset 폴더>
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func draw(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let body = NSRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    let path = NSBezierPath(roundedRect: body, xRadius: s * 0.18, yRadius: s * 0.18)
    NSGradient(starting: NSColor(srgbRed: 0.27, green: 0.28, blue: 0.38, alpha: 1),
               ending: NSColor(srgbRed: 0.08, green: 0.08, blue: 0.12, alpha: 1))!.draw(in: path, angle: -90)
    // LCD 판
    let lcd = NSRect(x: s * 0.2, y: s * 0.2, width: s * 0.6, height: s * 0.6)
    NSColor.black.setFill()
    NSBezierPath(roundedRect: lcd, xRadius: s * 0.06, yRadius: s * 0.06).fill()
    // 스펙트럼 막대
    let heights: [CGFloat] = [0.35, 0.6, 0.85, 0.7, 0.5, 0.75, 0.4]
    let bw = lcd.width / CGFloat(heights.count * 2 + 1)
    for (i, h) in heights.enumerated() {
        let x = lcd.minX + bw * CGFloat(i * 2 + 1)
        let bar = NSRect(x: x, y: lcd.minY + lcd.height * 0.12, width: bw, height: lcd.height * 0.76 * h)
        NSGradient(colors: [NSColor(srgbRed: 0.1, green: 0.65, blue: 0.06, alpha: 1),
                            NSColor(srgbRed: 0.84, green: 0.71, blue: 0.13, alpha: 1),
                            NSColor(srgbRed: 0.94, green: 0.19, blue: 0.06, alpha: 1)])!
            .draw(in: NSBezierPath(roundedRect: bar, xRadius: bw * 0.2, yRadius: bw * 0.2), angle: 90)
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for base in [16, 32, 128, 256, 512] {
    try draw(base).write(to: out.appendingPathComponent("icon_\(base)x\(base).png"))
    try draw(base * 2).write(to: out.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
