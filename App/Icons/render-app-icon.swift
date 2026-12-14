import AppKit

// CommutePeek: a route joining an origin to an arrival-time dial.
// Editable vector geometry; run `swift App/Icons/render-app-icon.swift` at repo root.
let destination = URL(fileURLWithPath: "App/Icons", isDirectory: true)
let iconset = destination.appendingPathComponent("CommutePeek.iconset", isDirectory: true)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}
func render(pixels: Int) throws -> Data {
    let image = NSImage(size: NSSize(width: 1024, height: 1024), flipped: false) { _ in
        let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.23)
        shadow.shadowBlurRadius = 24
        shadow.shadowOffset = NSSize(width: 0, height: -12)
        shadow.set()
        color(0x1253BC).setFill(); tile.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSGradient(starting: color(0x1042A3), ending: color(0x258DE8))!.draw(in: tile, angle: 65)
        // A restrained rim separates the tile from both light and dark desktops.
        NSColor.white.withAlphaComponent(0.22).setStroke()
        tile.lineWidth = 2; tile.stroke()

        let route = NSBezierPath()
        route.move(to: NSPoint(x: 313, y: 316))
        route.line(to: NSPoint(x: 313, y: 432))
        route.curve(to: NSPoint(x: 399, y: 518), controlPoint1: NSPoint(x: 313, y: 486), controlPoint2: NSPoint(x: 345, y: 518))
        route.line(to: NSPoint(x: 544, y: 518))
        route.curve(to: NSPoint(x: 630, y: 604), controlPoint1: NSPoint(x: 598, y: 518), controlPoint2: NSPoint(x: 630, y: 550))
        route.line(to: NSPoint(x: 630, y: 680))
        route.lineWidth = 58; route.lineCapStyle = .round; route.lineJoinStyle = .round
        NSColor.white.setStroke(); route.stroke()

        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: 259, y: 262, width: 108, height: 108)).fill()
        color(0x145AB8).setFill()
        NSBezierPath(ovalIn: NSRect(x: 292, y: 295, width: 42, height: 42)).fill()

        let clock = NSBezierPath(ovalIn: NSRect(x: 530, y: 610, width: 224, height: 224))
        color(0xFFD05B).setFill(); clock.fill()
        let hands = NSBezierPath()
        hands.move(to: NSPoint(x: 642, y: 786))
        hands.line(to: NSPoint(x: 642, y: 722))
        hands.line(to: NSPoint(x: 687, y: 697))
        hands.lineWidth = 22; hands.lineCapStyle = .round; hands.lineJoinStyle = .round
        color(0x123F87).setStroke(); hands.stroke()
        return true
    }
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                  isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current?.imageInterpolation = .high
    image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels))
    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 2 ? "@2x" : ""
        try render(pixels: size * scale).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)\(suffix).png"))
    }
}
try render(pixels: 1024).write(to: destination.appendingPathComponent("CommutePeek.png"))
try render(pixels: 256).write(to: destination.appendingPathComponent("CommutePeek-preview.png"))
let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", destination.appendingPathComponent("CommutePeek.icns").path]
try iconutil.run(); iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { fatalError("iconutil failed") }
try FileManager.default.removeItem(at: iconset)
