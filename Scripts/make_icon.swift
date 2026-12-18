// 在 macOS 上生成 1024x1024 应用图标（构建时由 GitHub Actions 调用）
// 用法: swift Scripts/make_icon.swift <输出路径.png>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let S: CGFloat = 1024
let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon-1024.png"

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil,
                          width: Int(S),
                          height: Int(S),
                          bitsPerComponent: 8,
                          bytesPerRow: 0,
                          space: colorSpace,
                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
    fatalError("无法创建绘图上下文")
}
ctx.setAllowsAntialiasing(true)
ctx.setShouldAntialias(true)
ctx.interpolationQuality = .high

func rgb(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: colorSpace, components: [CGFloat(r) / 255, CGFloat(g) / 255, CGFloat(b) / 255, a])!
}

// 把“左上角为原点”的矩形转换为 CoreGraphics 左下角坐标系
func rect(x: CGFloat, top: CGFloat, w: CGFloat, h: CGFloat) -> CGRect {
    CGRect(x: x, y: S - top - h, width: w, height: h)
}

// 1. 对角渐变背景（左上 蓝 -> 右下 青蓝）
let bgColors = [rgb(0x1F, 0x4B, 0xE6), rgb(0x2F, 0xB3, 0xF5)] as CFArray
if let gradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0, 1]) {
    ctx.drawLinearGradient(gradient,
                           start: CGPoint(x: 0, y: S),
                           end: CGPoint(x: S, y: 0),
                           options: [])
}

// 2. 左上角柔和白色高光
let glowColors = [rgb(255, 255, 255, 0.30), rgb(255, 255, 255, 0.0)] as CFArray
if let glow = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0, 1]) {
    ctx.drawRadialGradient(glow,
                           startCenter: CGPoint(x: S * 0.18, y: S * 0.90), startRadius: 0,
                           endCenter: CGPoint(x: S * 0.18, y: S * 0.90), endRadius: S * 0.62,
                           options: [])
}

// 3. 右下角深蓝阴影，增加层次
let shadeColors = [rgb(0x0B, 0x2A, 0x8C, 0.42), rgb(0x0B, 0x2A, 0x8C, 0.0)] as CFArray
if let shade = CGGradient(colorsSpace: colorSpace, colors: shadeColors, locations: [0, 1]) {
    ctx.drawRadialGradient(shade,
                           startCenter: CGPoint(x: S * 0.95, y: S * 0.05), startRadius: 0,
                           endCenter: CGPoint(x: S * 0.95, y: S * 0.05), endRadius: S * 0.70,
                           options: [])
}

// 4. 手机轮廓
let cw: CGFloat = S * 0.36
let ch: CGFloat = S * 0.66
let cx = S * 0.50
let cy = S * 0.50
let left = cx - cw / 2
let top = cy - ch / 2
let corner = cw * 0.26
let stroke = S * 0.030

ctx.setFillColor(rgb(255, 255, 255))
ctx.addPath(CGPath(roundedRect: rect(x: left, top: top, w: cw, h: ch),
                   cornerWidth: corner, cornerHeight: corner, transform: nil))
ctx.fillPath()

// 5. 屏幕内区
ctx.setFillColor(rgb(0x2A, 0x6C, 0xF0))
ctx.addPath(CGPath(roundedRect: rect(x: left + stroke, top: top + stroke, w: cw - stroke * 2, h: ch - stroke * 2),
                   cornerWidth: corner * 0.78, cornerHeight: corner * 0.78, transform: nil))
ctx.fillPath()

// 6. 灵动岛
let islandW = cw * 0.34
let islandH = cw * 0.085
ctx.setFillColor(rgb(255, 255, 255))
ctx.addPath(CGPath(roundedRect: rect(x: cx - islandW / 2, top: top + stroke + cw * 0.07, w: islandW, h: islandH),
                   cornerWidth: islandH / 2, cornerHeight: islandH / 2, transform: nil))
ctx.fillPath()

// 7. 白色圆形信息徽标
let badgeR = cw * 0.26
let badgeTopCenter = top + ch / 2 + ch * 0.02
let badgeCenter = CGPoint(x: cx, y: S - badgeTopCenter)
ctx.setFillColor(rgb(255, 255, 255))
ctx.addEllipse(in: CGRect(x: badgeCenter.x - badgeR, y: badgeCenter.y - badgeR, width: badgeR * 2, height: badgeR * 2))
ctx.fillPath()

// 8. 圆形内的 “i”
let barW = badgeR * 0.24
let barH = badgeR * 0.78
let barTop = badgeTopCenter - badgeR * 0.02
ctx.setFillColor(rgb(0x1F, 0x55, 0xE0))
ctx.addPath(CGPath(roundedRect: rect(x: cx - barW / 2, top: barTop, w: barW, h: barH),
                   cornerWidth: barW / 2, cornerHeight: barW / 2, transform: nil))
ctx.fillPath()

let dotR = barW * 0.62
let dotTopCenter = badgeTopCenter - badgeR * 0.40
let dotCenter = CGPoint(x: cx, y: S - dotTopCenter)
ctx.addEllipse(in: CGRect(x: dotCenter.x - dotR, y: dotCenter.y - dotR, width: dotR * 2, height: dotR * 2))
ctx.fillPath()

// 9. 导出 PNG（无透明通道）
guard let image = ctx.makeImage() else { fatalError("无法生成图像") }
let url = URL(fileURLWithPath: outputPath)
guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fatalError("无法创建输出文件: \(outputPath)")
}
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { fatalError("写入 PNG 失败") }
print("App icon written to \(outputPath)")
