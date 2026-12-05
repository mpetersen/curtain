<img src="Icon/AppIcon.png" width="128" alt="Curtain app icon">

# curtain

An app to disable your microphone and sound during a video conference. It lives only in the macOS menu bar.

## Usage

| Action | Result |
| --- | --- |
| **Left click** on the curtain icon | Toggles the curtains between open and closed. |
| **Right click** (or Control-click) | Opens the context menu. It shows the version (e.g. *Curtain 1.0.5*) and **Quit**. |

**Closing the curtains** (the icon shows closed curtains):

- mutes the microphone (sets the input volume to 0),
- mutes the sound output.

**Opening the curtains** (the icon shows open curtains) puts back exactly the state from before they were closed. If the microphone was already at 0 or the sound was already muted, it stays that way. Curtain only undoes what it changed.

If you quit Curtain while the curtains are closed, it restores the previous state first, so you are never left muted.

### Camera

Curtain shows when **any app is using a camera**: a lens appears in the middle of the icon, the tooltip says *Camera is in use*, and the context menu shows *Camera: in use*. This is a reminder: if you close the curtains while the camera is still on, you will see it.

Curtain **cannot turn the camera off**. macOS has no public API that lets an ordinary app turn the camera off for other apps. Unloading drivers needs root and is undone straight away, and an app cannot install a configuration profile without an administrator (or MDM). Microsoft Teams used to have a local API for this, but Microsoft removed it on June 30, 2026. Cover the camera, or turn it off in your video app.

## Build & run

You need macOS 13 or later and the Swift toolchain (Xcode or the Command Line Tools).

```sh
./build-app.sh          # builds Curtain.app in this directory and bumps the patch version in VERSION
open Curtain.app
```

To install it, move `Curtain.app` to `/Applications`. To start it automatically, add it under *System Settings → General → Login Items*.

For development, `swift run` also works.

## How it works

- `Sources/Curtain/main.swift`: the menu bar item, click handling and the open/closed state.
- `Sources/Curtain/Audio.swift`: reads and sets the input volume and output mute through AppleScript's `volume settings`. This needs no special permissions.
- `Sources/Curtain/Camera.swift`: watches every camera's `kCMIODevicePropertyDeviceIsRunningSomewhere` property through Core Media IO. Reading it needs no camera permission, and Curtain never opens the camera itself.
- `Sources/Curtain/Icon.swift`: draws the two curtain icons as template images, so they adapt to light and dark menu bars.
- `Icon/make-icon.swift`: draws the app icon and writes `Icon/AppIcon.icns`. Run `swift Icon/make-icon.swift` after you change it.

Curtain sets the input volume of the *default* input device. Some microphones have no software volume control. For those, macOS cannot mute the microphone this way.
