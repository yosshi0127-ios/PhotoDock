// アプリアイコン（通常・ダーク・色合い付き）を 1024px で描き出す。
// 使い方: swift scripts/make-app-icon.swift PhotoDock/PhotoDock/Resources/Assets.xcassets/AppIcon.appiconset
//
// 絵は「検診の結果票」。クリップボードに、確認済みの行が3つと、判定の輪と「A」。

import AppKit
import CoreText

let out = CommandLine.arguments[1]
let size: CGFloat = 1024

func color(_ hex: UInt32) -> CGColor {
    CGColor(
        red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: 1
    )
}

struct Palette {
    /// 地（上から下へのグラデーション）
    let top: UInt32
    let bottom: UInt32
    /// 結果票の紙
    let board: UInt32
    /// 上の留め具と、その縁
    let clip: UInt32
    let clipEdge: UInt32
    /// 確認済みの丸・判定の輪・「A」
    let mark: UInt32
    /// 行の線
    let line: UInt32
}

func roundedRect(_ ctx: CGContext, _ rect: CGRect, _ radius: CGFloat) {
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
}

func render(name: String, _ palette: Palette) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0, space: space,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    )!

    let gradient = CGGradient(
        colorsSpace: space, colors: [color(palette.top), color(palette.bottom)] as CFArray, locations: [0, 1]
    )!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: size), end: .zero, options: [])

    // 図形は左上を原点にして描く（座標を画面の見た目と同じ向きで書けるように）
    ctx.saveGState()
    ctx.translateBy(x: 0, y: size)
    ctx.scaleBy(x: 1, y: -1)

    // 紙
    ctx.setFillColor(color(palette.board))
    roundedRect(ctx, CGRect(x: 232, y: 216, width: 560, height: 644), 64)
    ctx.fillPath()

    // 留め具
    let clip = CGRect(x: 392, y: 150, width: 240, height: 128)
    ctx.setFillColor(color(palette.clip))
    roundedRect(ctx, clip, 44)
    ctx.fillPath()
    ctx.setStrokeColor(color(palette.clipEdge))
    ctx.setLineWidth(28)
    roundedRect(ctx, clip, 44)
    ctx.strokePath()

    // 確認済みの行。下の行ほど短くして、右下に判定の輪の場所を空ける
    for (y, width) in [(410.0, 300.0), (520.0, 240.0), (630.0, 130.0)] {
        ctx.setFillColor(color(palette.mark))
        ctx.fillEllipse(in: CGRect(x: 334 - 36, y: y - 36, width: 72, height: 72))
        ctx.setFillColor(color(palette.line))
        roundedRect(ctx, CGRect(x: 400, y: y - 20, width: width, height: 40), 20)
        ctx.fillPath()
    }

    // 判定の輪
    let ringCenter = CGPoint(x: 650, y: 726)
    ctx.setStrokeColor(color(palette.mark))
    ctx.setLineWidth(30)
    ctx.strokeEllipse(in: CGRect(x: ringCenter.x - 92, y: ringCenter.y - 92, width: 184, height: 184))
    ctx.restoreGState()

    // 「A」。アプリの判定と同じ、丸ゴシック系の太字。文字は上下を返さずに描く
    let base = NSFont.systemFont(ofSize: 124, weight: .bold)
    let font = NSFont(descriptor: base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor, size: 124) ?? base
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "A", attributes: [
        .font: font, .foregroundColor: NSColor(cgColor: color(palette.mark))!
    ]))
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    ctx.textPosition = CGPoint(x: ringCenter.x - bounds.midX, y: (size - ringCenter.y) - bounds.midY)
    CTLineDraw(line, ctx)

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/\(name).png"))
}

// 通常: テーマの緑の地に、白い紙
render(name: "AppIcon", Palette(
    top: 0x15806E, bottom: 0x0B5548, board: 0xFFFFFF, clip: 0x9FE1CB, clipEdge: 0x0F6B5C, mark: 0x0F6B5C, line: 0xC9DDD7
))
// ダーク: 暗い地に、暗い紙とミント色の印
render(name: "AppIcon-Dark", Palette(
    top: 0x1A2420, bottom: 0x0C1210, board: 0x2A3833, clip: 0x5CC4AE, clipEdge: 0x141C19, mark: 0x5CC4AE, line: 0x43554E
))
// 色合い付き: 色は OS が付けるので、明暗だけで描く
render(name: "AppIcon-Tinted", Palette(
    top: 0x000000, bottom: 0x000000, board: 0xE6E6E6, clip: 0xB4B4B4, clipEdge: 0x000000, mark: 0x3A3A3A, line: 0xB4B4B4
))
