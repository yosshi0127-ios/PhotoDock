// アプリアイコン（通常・ダーク・色合い付き）を 1024px で描き出す。
// 使い方: swift scripts/make-app-icon.swift PhotoDock/PhotoDock/Resources/Assets.xcassets/AppIcon.appiconset

import AppKit
import CoreText

let out = CommandLine.arguments[1]
let size = 1024

func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

func render(name: String, top: UInt32, bottom: UInt32, mark: UInt32) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let gradient = CGGradient(colorsSpace: space, colors: [color(top), color(bottom)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: size), end: CGPoint(x: 0, y: 0), options: [])

    // 判定の輪
    ctx.setStrokeColor(color(mark))
    ctx.setLineWidth(60)
    ctx.strokeEllipse(in: CGRect(x: 512 - 292, y: 512 - 292, width: 584, height: 584))

    // 「A」。アプリの判定と同じ、丸ゴシック系の太字
    let base = NSFont.systemFont(ofSize: 400, weight: .bold)
    let descriptor = base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor
    let font = NSFont(descriptor: descriptor, size: 400) ?? base
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "A", attributes: [
        .font: font, .foregroundColor: NSColor(cgColor: color(mark))!
    ]))
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    ctx.textPosition = CGPoint(x: 512 - bounds.midX, y: 512 - bounds.midY)
    CTLineDraw(line, ctx)

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/\(name).png"))
}

render(name: "AppIcon", top: 0x15806E, bottom: 0x0B5548, mark: 0xFFFFFF)
render(name: "AppIcon-Dark", top: 0x1A2420, bottom: 0x0C1210, mark: 0x5CC4AE)
render(name: "AppIcon-Tinted", top: 0x000000, bottom: 0x000000, mark: 0xE6E6E6)
