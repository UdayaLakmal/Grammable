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

    static let repositoryURL = URL(string: "https://github.com/UdayaLakmal/Grammable")!
    static let releasesURL = URL(string: "https://github.com/UdayaLakmal/Grammable/releases")!
    static let issuesURL = URL(string: "https://github.com/UdayaLakmal/Grammable/issues")!
    static let sponsorURL = URL(string: "https://ko-fi.com/udayalakmal")!
    static let privacyURL = URL(string: "https://github.com/UdayaLakmal/Grammable/blob/main/PRIVACY.md")!
    static let presetsURL = URL(string: "https://github.com/UdayaLakmal/Grammable/tree/main/presets")!

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    /// Draws the Grammable mark (three lines of text, the last one ticked, and a spark) in
    /// black inside `rect`. Used by the menu bar icon and the pop-up button; the app icon
    /// (scripts/make-icon.swift) draws the same shape.
    static func drawMark(in rect: NSRect) {
        func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
            NSPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        NSColor.black.set()
        let width = rect.width * 0.115
        for (y, end) in [(CGFloat(0.76), CGFloat(0.66)), (0.50, 0.58), (0.24, 0.30)] {
            let line = NSBezierPath()
            line.move(to: p(0.10, y))
            line.line(to: p(end, y))
            line.lineWidth = width
            line.lineCapStyle = .round
            line.stroke()
        }
        let check = NSBezierPath()
        check.move(to: p(0.46, 0.30))
        check.line(to: p(0.60, 0.15))
        check.line(to: p(0.92, 0.50))
        check.lineWidth = width
        check.lineCapStyle = .round
        check.lineJoinStyle = .round
        check.stroke()

        // Four-point spark in the top-right corner: the "AI" hint.
        let c = p(0.88, 0.82), r = rect.width * 0.17, w = rect.width * 0.045
        let spark = NSBezierPath()
        spark.move(to: NSPoint(x: c.x, y: c.y + r))
        spark.line(to: NSPoint(x: c.x + w, y: c.y + w))
        spark.line(to: NSPoint(x: c.x + r, y: c.y))
        spark.line(to: NSPoint(x: c.x + w, y: c.y - w))
        spark.line(to: NSPoint(x: c.x, y: c.y - r))
        spark.line(to: NSPoint(x: c.x - w, y: c.y - w))
        spark.line(to: NSPoint(x: c.x - r, y: c.y))
        spark.line(to: NSPoint(x: c.x - w, y: c.y + w))
        spark.close()
        spark.fill()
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
