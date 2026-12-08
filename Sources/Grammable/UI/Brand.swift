// Grammable — Copyright (C) 2026 Udaya Lakmal — GPL-3.0-or-later

import AppKit
import SwiftUI
import GrammableCore

enum Brand {
    static let indigo = Color(red: 0.31, green: 0.27, blue: 0.90)
    static let violet = Color(red: 0.58, green: 0.20, blue: 0.92)
    static let pink = Color(red: 0.93, green: 0.28, blue: 0.60)

    static let gradient = LinearGradient(
        colors: [indigo, violet, pink], startPoint: .topLeading, endPoint: .bottomTrailing
    )

    /// For text and symbols drawn on the window background: the brand gradient in light mode,
    /// a lighter version in dark mode so it stays readable. Fills (the pop-up button, a
    /// hovered menu row) keep `gradient`, which carries white content.
    static let textGradient = LinearGradient(
        colors: [
            adaptive(light: 0x4F46E5, dark: 0xA5B4FC),
            adaptive(light: 0x9333EA, dark: 0xD0A6FF),
            adaptive(light: 0xEC4899, dark: 0xF9A8D4),
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        func ns(_ hex: UInt32) -> NSColor {
            NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? ns(dark) : ns(light)
        })
    }

    static let repositoryURL = URL(string: "https://github.com/UdayaLakmal/Grammable")!
    static let releasesURL = URL(string: "https://github.com/UdayaLakmal/Grammable/releases")!
    static let issuesURL = URL(string: "https://github.com/UdayaLakmal/Grammable/issues")!
    static let sponsorURL = URL(string: "https://ko-fi.com/udayalakmal")!
    static let privacyURL = URL(string: "https://github.com/UdayaLakmal/Grammable/blob/main/PRIVACY.md")!
    static let presetsURL = URL(string: "https://github.com/UdayaLakmal/Grammable/tree/main/presets")!

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    /// Draws the Grammable mark (a speech bubble with a "G" cut out of it) in black inside
    /// `rect`. Used by the menu bar icon and the pop-up button; the app icon
    /// (scripts/make-icon.swift) draws the same shape.
    static func drawMark(in rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        ctx.saveGState()
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        ctx.setFillColor(NSColor.black.cgColor)
        let box = CGRect(origin: p(0.04, 0.22), size: CGSize(width: rect.width * 0.92, height: rect.height * 0.70))
        ctx.addPath(CGPath(roundedRect: box, cornerWidth: rect.width * 0.22, cornerHeight: rect.width * 0.22, transform: nil))
        let tail = CGMutablePath()
        tail.move(to: p(0.22, 0.26)); tail.addLine(to: p(0.14, 0.04)); tail.addLine(to: p(0.46, 0.26)); tail.closeSubpath()
        ctx.addPath(tail)
        ctx.fillPath()

        // The "G", cut out of the bubble.
        ctx.setBlendMode(.clear)
        let size = rect.height * 0.56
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
    }

    /// The mark as a template image, tinted by SwiftUI's foreground style.
    static func markImage(size: CGFloat) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
            drawMark(in: rect)
            return true
        }
        image.isTemplate = true
        return image
    }

    /// Menu bar icon: the Grammable mark, drawn as a template image so it
    /// follows light/dark menu bars automatically.
    static func menuBarImage(enabled: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { _ in
            drawMark(in: NSRect(x: 0.5, y: 1, width: 17, height: 16))

            if !enabled {
                let slash = NSBezierPath()
                slash.move(to: NSPoint(x: 1, y: 1))
                slash.line(to: NSPoint(x: 17, y: 17))
                slash.lineWidth = 1.8
                slash.lineCapStyle = .round
                NSColor.black.setStroke()
                slash.stroke()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = enabled ? "Grammable" : "Grammable (paused)"
        return image
    }
}

/// Small "On-device" / "Cloud" badge so users always know where their text goes.
struct PrivacyBadge: View {
    let backend: BackendID

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: backend.isOnDevice ? "lock.fill" : "cloud.fill")
                .font(.system(size: 8, weight: .bold))
            Text(backend.isOnDevice ? "On-device" : "Cloud")
                .font(.system(size: 9, weight: .semibold))
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .foregroundStyle(backend.isOnDevice ? Color.green : Color.blue)
        .background(Capsule().fill((backend.isOnDevice ? Color.green : Color.blue).opacity(0.14)))
        .help(backend.privacyNote)
    }
}
