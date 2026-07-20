import AppKit
import Foundation

// Usage: swift render_icon.swift <emoji> <out.png> <hexTop> <hexBottom>
let args = CommandLine.arguments
let emoji = args[1]
let outPath = args[2]
let hexTop = args.count > 3 ? args[3] : "7C4DFF"
let hexBottom = args.count > 4 ? args[4] : "FF8A3D"

func color(_ hex: String) -> NSColor {
    var v: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&v)
    return NSColor(
        srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
        green: CGFloat((v >> 8) & 0xFF) / 255,
        blue: CGFloat(v & 0xFF) / 255,
        alpha: 1
    )
}

let size = 1024
let rect = NSRect(x: 0, y: 0, width: size, height: size)
let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

let gradient = NSGradient(colors: [color(hexTop), color(hexBottom)])!
gradient.draw(in: rect, angle: -45)

let fontSize: CGFloat = 640
let font = NSFont(name: "Apple Color Emoji", size: fontSize)!
let str = NSAttributedString(string: emoji, attributes: [.font: font])
let strSize = str.size()
str.draw(at: NSPoint(x: (CGFloat(size) - strSize.width) / 2,
                     y: (CGFloat(size) - strSize.height) / 2))

NSGraphicsContext.restoreGraphicsState()

let png = bitmap.representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: outPath))
print("wrote \(outPath)")
