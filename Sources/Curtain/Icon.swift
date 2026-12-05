import AppKit

/// Draws the menu bar icons as template images (they adapt to light/dark menu bars).
enum Icon {
    static func curtains(closed: Bool, cameraOn: Bool = false) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setFill()
            NSRect(x: 1, y: 15, width: 16, height: 1.5).fill()  // curtain rod
            NSRect(x: 0.5, y: 1, width: 17, height: 2).fill()   // stage

            if closed {
                NSRect(x: 2, y: 4, width: 6.5, height: 10).fill()
                NSRect(x: 9.5, y: 4, width: 6.5, height: 10).fill()
            } else {
                drape(mirrored: false).fill()
                drape(mirrored: true).fill()
            }
            if cameraOn {
                // A "lens" in the middle of the stage, with a clear ring so it
                // stays visible on top of closed curtains.
                NSGraphicsContext.current?.compositingOperation = .clear
                NSBezierPath(ovalIn: NSRect(x: 5.5, y: 5.5, width: 7, height: 7)).fill()
                NSGraphicsContext.current?.compositingOperation = .sourceOver
                NSBezierPath(ovalIn: NSRect(x: 6.75, y: 6.75, width: 4.5, height: 4.5)).fill()
            }
            return true
        }
        image.isTemplate = true
        return image
    }

    /// A drape gathered to one side of the window.
    private static func drape(mirrored: Bool) -> NSBezierPath {
        let x: (CGFloat) -> CGFloat = { mirrored ? 18 - $0 : $0 }
        let path = NSBezierPath()
        path.move(to: NSPoint(x: x(2), y: 14))
        path.line(to: NSPoint(x: x(7), y: 14))
        path.curve(to: NSPoint(x: x(4.5), y: 4),
                   controlPoint1: NSPoint(x: x(3.5), y: 10),
                   controlPoint2: NSPoint(x: x(3.5), y: 7))
        path.line(to: NSPoint(x: x(2), y: 4))
        path.close()
        return path
    }
}
