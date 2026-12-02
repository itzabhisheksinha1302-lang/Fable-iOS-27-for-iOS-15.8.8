# FABLE iOS 27

A rootless jailbreak tweak project aiming to recreate selected iOS 27-style system interfaces on iOS 15.8.8, targeting the iPhone 6s (arm64) and Dopamine/Sileo.

## Current status

This is an initial source scaffold, not a finished tweak or a tested Debian package. It establishes the Theos rootless build structure, preference loading, a reusable UIKit material surface, and an early Dynamic Island simulation shell. Device-specific integration and testing are still required.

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

- LockStudio: live Lock Screen editor, adjustable clock, custom widgets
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
- The current Island controller is a visual starting point. It does not yet read Now Playing metadata, timer state, torch state, charging state or notification events.
- A convincing glass surface requires real backdrop blur, translucency, edge highlights and material response. Blur must be used selectively because the iPhone 6s has limited memory and GPU resources.
- Private SpringBoard APIs are version-sensitive. Every hook must be validated on the target iOS build before release.

## Recovery

Test with a known recovery path and keep a way to disable or uninstall the tweak if SpringBoard fails to launch. Back up the device before installing experimental builds.
