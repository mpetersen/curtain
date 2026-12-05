import Foundation

/// Reads and changes the system microphone and speaker state via AppleScript's
/// `volume settings`, which needs no special permissions.
enum Audio {
    struct State {
        var inputVolume: Int32?  // nil if the input device has no volume control
        var outputMuted: Bool?   // nil if it could not be read
    }

    static func current() -> State {
        let input = run("input volume of (get volume settings)")
        let muted = run("output muted of (get volume settings)")
        return State(
            inputVolume: input?.descriptorType == typeSInt32 ? input?.int32Value : nil,
            outputMuted: muted?.booleanValue
        )
    }

    static func silence() {
        run("set volume input volume 0")
        run("set volume with output muted")
    }

    static func restore(_ state: State) {
        if let volume = state.inputVolume {
            run("set volume input volume \(volume)")
        }
        if let muted = state.outputMuted {
            run(muted ? "set volume with output muted" : "set volume without output muted")
        }
    }

    @discardableResult
    private static func run(_ source: String) -> NSAppleEventDescriptor? {
        var error: NSDictionary?
        let result = NSAppleScript(source: source)?.executeAndReturnError(&error)
        if let error { NSLog("Curtain: AppleScript '%@' failed: %@", source, error) }
        return result
    }
}
