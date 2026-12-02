# FABLE iOS 27

A rootless jailbreak tweak project aiming to recreate selected iOS 27-style system interfaces on iOS 15.8.8, targeting the iPhone 6s (arm64) and Dopamine/Sileo.

## Current status

The project now includes a first interactive customisation panel, a reusable UIKit blur-material surface, persistent customisation preferences, and an early Dynamic Island simulation shell. It is still an early development build: it has not been compiled or tested on an iPhone 6s, and it is not a finished or released Debian package.

## Build environment

- Theos
- iOS SDK with iOS 15.0 deployment target
- arm64 architecture
- Rootless package scheme
- Dopamine jailbreak
- Sileo package manager

Build with:

    make package

The package should be generated under .theos/packages/.

## Planned modules

- LockStudio: native-style Lock Screen entry point, live editor, adjustable clock, custom widgets
- DepthEngine: wallpaper segmentation/layers and spatial effects
- HomeStudio: icon appearance, labels, dock, widgets and App Library styling
- ControlCentre: pages, control sizes/shapes and custom controls
- DynamicIsland: compact/expanded activity presentation
- SystemUI: alerts, notifications, keyboard and status bar styling
- NativeApps: selected iOS 15 Apple app navigation and tab-bar styling
- Intelligence: Siri-style orb interface with optional online Gemini API integration

## Compatibility notes

- iPhone 6s is a notchless 4.7-inch device. The Island must respect the existing status-bar layout and must not assume Dynamic Island hardware.
- iOS 15 does not provide newer Lock Screen widget/editor or Live Activities APIs. FABLE needs custom compatible UI and carefully scoped SpringBoard integration.
- Long-press the simulated Island to open the current FABLE customiser. It includes preview controls for clock width, height and colour, clock layout, icon appearance, wallpaper dimming and glass intensity. These values are currently saved as preferences; most are not yet connected to system-wide SpringBoard rendering.
- The current Island controller is a visual starting point. It does not yet read Now Playing metadata, timer state, torch state, charging state or notification events.
- A convincing glass surface requires real backdrop blur, translucency, edge highlights and material response. Blur must be used selectively because the iPhone 6s has limited memory and GPU resources.
- Private SpringBoard APIs are version-sensitive. Every hook must be validated on the target iOS build before release.

## Recovery

Test with a known recovery path and keep a way to disable or uninstall the tweak if SpringBoard fails to launch. Back up the device before installing experimental builds.
