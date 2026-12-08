#!/usr/bin/env swift
// Renders the Grammable app icon (1024×1024 PNG) with CoreGraphics — no design tools needed.
// Usage: swift scripts/make-icon.swift <output.png>
// Grammable — Copyright (C) 2026 Udaya Lakmal — GPL-3.0-or-later

import AppKit

let output = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"
let S: CGFloat = 1024

let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S), bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}
let space = CGColorSpaceCreateDeviceRGB()

// macOS Big Sur+ icon grid: 824pt rounded square centred in 1024 with a soft shadow.
let inset: CGFloat = 100
let tile = CGRect(x: inset, y: inset, width: S - inset * 2, height: S - inset * 2)
let radius: CGFloat = 185
let tilePath = CGPath(roundedRect: tile, cornerWidth: radius, cornerHeight: radius, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: color(0x1E1050, 0.30))
ctx.addPath(tilePath)
ctx.setFillColor(color(0x4F46E5))
ctx.fillPath()
ctx.restoreGState()

// Background gradient: indigo → violet → pink.
ctx.saveGState()
ctx.addPath(tilePath)
ctx.clip()
let bg = CGGradient(colorsSpace: space,
                    colors: [color(0x4338CA), color(0x9333EA), color(0xEC4899)] as CFArray,
                    locations: [0, 0.55, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: tile.minX, y: tile.maxY), end: CGPoint(x: tile.maxX, y: tile.minY), options: [])

// Soft glow top-left for depth.
let glow = CGGradient(colorsSpace: space, colors: [color(0xFFFFFF, 0.28), color(0xFFFFFF, 0)] as CFArray, locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: tile.minX + 200, y: tile.maxY - 160), startRadius: 0,
                       endCenter: CGPoint(x: tile.minX + 200, y: tile.maxY - 160), endRadius: 560, options: [])
ctx.restoreGState()

// The mark: a speech bubble with a "G" cut out of it (same shape as Brand.drawMark in the
// app, mapped into a 560pt box).
let box = CGRect(x: 232, y: 232, width: 560, height: 560)
func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: box.minX + x * box.width, y: box.minY + y * box.height) }

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 22, color: color(0x2A0A5E, 0.45))
ctx.beginTransparencyLayer(auxiliaryInfo: nil)
ctx.setFillColor(color(0xFFFFFF))
let bubble = CGRect(origin: p(0.04, 0.22), size: CGSize(width: box.width * 0.92, height: box.height * 0.70))
ctx.addPath(CGPath(roundedRect: bubble, cornerWidth: box.width * 0.22, cornerHeight: box.width * 0.22, transform: nil))
let tail = CGMutablePath()
tail.move(to: p(0.22, 0.26)); tail.addLine(to: p(0.14, 0.04)); tail.addLine(to: p(0.46, 0.26)); tail.closeSubpath()
ctx.addPath(tail)
ctx.fillPath()

ctx.setBlendMode(.clear)
let size = box.height * 0.56
let base = NSFont.systemFont(ofSize: size, weight: .black)
let font = base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: size) } ?? base
let line = CTLineCreateWithAttributedString(
    NSAttributedString(string: "G", attributes: [.font: font, .foregroundColor: NSColor.black]))
let bounds = CTLineGetImageBounds(line, ctx)
let center = p(0.50, 0.57)
ctx.textPosition = CGPoint(x: center.x - bounds.midX, y: center.y - bounds.midY)
CTLineDraw(line, ctx)
ctx.endTransparencyLayer()
ctx.restoreGState()

NSGraphicsContext.restoreGraphicsState()
let png = rep.representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: output))
print("Wrote \(output)")
