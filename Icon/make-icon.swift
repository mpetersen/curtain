// Generates Icon/AppIcon.icns. Run: swift Icon/make-icon.swift
import AppKit

func drawIcon(_ s: CGFloat) {
    let u = s / 1024  // design on a 1024 grid
    func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x * u, y: y * u) }

    // macOS-style rounded square with a margin, as in Apple's icon grid
    let tile = NSBezierPath(roundedRect: NSRect(x: 100 * u, y: 100 * u, width: 824 * u, height: 824 * u),
                            xRadius: 185 * u, yRadius: 185 * u)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
    shadow.shadowOffset = NSSize(width: 0, height: -10 * u)
    shadow.shadowBlurRadius = 24 * u
    shadow.set()
    NSColor.black.setFill(); tile.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSGraphicsContext.saveGraphicsState()
    tile.addClip()
    // night-blue background
    NSGradient(starting: NSColor(red: 0.13, green: 0.15, blue: 0.32, alpha: 1),
               ending: NSColor(red: 0.04, green: 0.05, blue: 0.13, alpha: 1))!
        .draw(in: tile, angle: -90)
    // warm stage light in the middle
    NSGradient(colors: [NSColor(red: 1, green: 0.86, blue: 0.55, alpha: 0.75),
                        NSColor(red: 1, green: 0.75, blue: 0.4, alpha: 0)])!
        .draw(fromCenter: p(512, 380), radius: 0, toCenter: p(512, 380), radius: 400 * u, options: [])

    // drapes, gathered to the sides
    for mirrored in [false, true] {
        let x: (CGFloat) -> CGFloat = { mirrored ? 1024 - $0 : $0 }
        let drape = NSBezierPath()
        drape.move(to: p(x(90), 820))
        drape.line(to: p(x(420), 820))
        drape.curve(to: p(x(235), 370), controlPoint1: p(x(380), 600), controlPoint2: p(x(260), 470))
        drape.curve(to: p(x(310), 230), controlPoint1: p(x(220), 300), controlPoint2: p(x(260), 250))
        drape.line(to: p(x(90), 230))
        drape.close()
        let red = NSColor(red: 0.82, green: 0.12, blue: 0.2, alpha: 1)
        let dark = NSColor(red: 0.45, green: 0.03, blue: 0.1, alpha: 1)
        // vertical folds
        NSGradient(colors: [dark, red, dark, red, dark, red, dark],
                   atLocations: [0, 0.15, 0.32, 0.5, 0.66, 0.84, 1],
                   colorSpace: .deviceRGB)!
            .draw(in: drape, angle: mirrored ? 180 : 0)
        // golden tieback
        let tie = NSBezierPath(roundedRect: NSRect(x: (mirrored ? 1024 - 262 : 82) * u, y: 352 * u,
                                                   width: 180 * u, height: 36 * u),
                               xRadius: 17 * u, yRadius: 17 * u)
        NSGradient(starting: NSColor(red: 1, green: 0.88, blue: 0.55, alpha: 1),
                   ending: NSColor(red: 0.85, green: 0.6, blue: 0.2, alpha: 1))!.draw(in: tie, angle: -90)
    }

    // wooden stage at the bottom, with a lit front edge
    NSGradient(starting: NSColor(red: 0.62, green: 0.38, blue: 0.2, alpha: 1),
               ending: NSColor(red: 0.36, green: 0.2, blue: 0.1, alpha: 1))!
        .draw(in: NSRect(x: 100 * u, y: 100 * u, width: 824 * u, height: 130 * u), angle: -90)
    NSColor(red: 0.85, green: 0.6, blue: 0.35, alpha: 1).setFill()
    NSRect(x: 100 * u, y: 222 * u, width: 824 * u, height: 12 * u).fill()
    NSColor(red: 0.25, green: 0.13, blue: 0.06, alpha: 1).setFill()
    NSRect(x: 100 * u, y: 170 * u, width: 824 * u, height: 6 * u).fill()

    // valance and golden rod
    NSGradient(starting: NSColor(red: 0.7, green: 0.07, blue: 0.16, alpha: 1),
               ending: NSColor(red: 0.45, green: 0.03, blue: 0.1, alpha: 1))!
        .draw(in: NSRect(x: 100 * u, y: 820 * u, width: 824 * u, height: 104 * u), angle: -90)
    NSGradient(starting: NSColor(red: 1, green: 0.88, blue: 0.55, alpha: 1),
               ending: NSColor(red: 0.85, green: 0.6, blue: 0.2, alpha: 1))!
        .draw(in: NSBezierPath(roundedRect: NSRect(x: 100 * u, y: 806 * u, width: 824 * u, height: 26 * u),
                               xRadius: 13 * u, yRadius: 13 * u), angle: -90)
    NSGraphicsContext.restoreGraphicsState()
}

let dir = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Icon")
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let px = size * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        drawIcon(CGFloat(px))
        let name = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
        try! rep.representation(using: .png, properties: [:])!.write(to: iconset.appendingPathComponent(name))
    }
}
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", dir.appendingPathComponent("AppIcon.icns").path]
try! task.run(); task.waitUntilExit()
try? FileManager.default.removeItem(at: dir.appendingPathComponent("AppIcon.png"))
try! FileManager.default.copyItem(at: iconset.appendingPathComponent("icon_512x512@2x.png"),
                                  to: dir.appendingPathComponent("AppIcon.png"))  // preview for the README
print("Wrote \(dir.path)/AppIcon.icns")
