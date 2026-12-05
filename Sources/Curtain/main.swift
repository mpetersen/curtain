import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private var saved: Audio.State?  // non-nil while the curtains are closed
    private let camera = CameraMonitor()
    private let cameraItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let title = menu.addItem(withTitle: ["Curtain", version].compactMap { $0 }.joined(separator: " "), action: nil, keyEquivalent: "")
        title.isEnabled = false
        cameraItem.isEnabled = false
        menu.addItem(cameraItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        if let button = statusItem.button {
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        camera.onChange = { [weak self] _ in self?.updateIcon() }
        updateIcon()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Never leave the user muted after quitting.
        if let saved { Audio.restore(saved) }
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else {
            toggle()
        }
    }

    private func toggle() {
        if let saved {
            Audio.restore(saved)
            self.saved = nil
        } else {
            saved = Audio.current()
            Audio.silence()
        }
        updateIcon()
    }

    private func updateIcon() {
        let closed = saved != nil
        let cameraOn = camera.inUse
        statusItem.button?.image = Icon.curtains(closed: closed, cameraOn: cameraOn)
        statusItem.button?.toolTip = (closed ? "Curtains closed – click to open" : "Curtains open – click to close")
            + (cameraOn ? "\nCamera is in use" : "")
        cameraItem.title = cameraOn ? "Camera: in use" : "Camera: not in use"
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)  // menu bar only, no Dock icon
    app.run()
}
