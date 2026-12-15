# SakugaSwift

A native SwiftUI reimplementation inspired by [Sakuga VFX](https://github.com/finktheartist/sakuga-vfx). The reference project is a JavaScript custom-element library; this package is an independent SwiftUI implementation and does not copy its JavaScript engine.

## Current controls

`SakugaButton` is a real SwiftUI `Button` with:

- A held squash and release rebound.
- The primary button's dark impact frame and tilt.
- A drawn burst, flying crystal chips, smoke puffs, and `ドン!` lettering.
- Optional completion checkmark binding and primary/secondary variants.
- A reduced-motion path: the impact sequence is skipped and the press uses a subtle scale change.

The reference uses traced hand-painted sound-effect lettering and more detailed effects. This first Swift slice uses SwiftUI `Canvas` shapes and system-rendered Japanese text, so it is a visual approximation rather than pixel-identical artwork.

`SakugaCheckbox` is a native SwiftUI button with a bound checked state, an ink-drawn checkmark, a short slash and shard sequence on check, and a small puff on uncheck. It exposes its label and checked state to accessibility and skips the transient effects when Reduce Motion is enabled. The effect drawing is a SwiftUI approximation of the reference component's canvas effects.

## Use

Add this package to an Xcode project, then:

```swift
import SakugaSwift

SakugaButton("Confirm") {
    save()
}

SakugaButton("Save", isComplete: $saved) {
    save()
}
```

For custom label content:

```swift
SakugaButton(action: save) {
    Label("Save", systemImage: "square.and.arrow.down")
}

struct SettingsView: View {
    @State private var accepted = false

    var body: some View {
        SakugaCheckbox("Accept the mission", isChecked: $accepted)
    }
}
```

## Build

Requires an Xcode installation with the iOS SDK to build for iOS and inspect the SwiftUI result in a simulator. This package declares iOS 17 and macOS 14 as minimum deployment targets.

```sh
swift build
```

## Demo app

The iOS demo and focused tap test live in `Examples/SakugaButtonDemo`. Generate the Xcode project with XcodeGen, then build or test it:

```sh
cd Examples/SakugaButtonDemo
xcodegen generate --spec project.yml
xcodebuild -project SakugaButtonDemo.xcodeproj -scheme SakugaButtonDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' test
```

If `xcode-select -p` points to Command Line Tools, set `DEVELOPER_DIR` to the active Xcode developer directory for `xcodebuild` and `xcrun`.

The original JavaScript reference is at [sakuga-vfx](https://github.com/finktheartist/sakuga-vfx).
