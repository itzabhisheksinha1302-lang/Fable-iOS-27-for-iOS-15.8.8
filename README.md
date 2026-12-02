# FABLE iOS 27

A rootless jailbreak tweak project aiming to recreate selected iOS 27-style system interfaces on iOS 15.8.8, targeting the iPhone 6s (arm64) and Dopamine/Sileo.

## Current status

The source now contains reusable UIKit blur materials; a main customiser; Lock Screen and Home Screen preview studios; a paged Control Centre preview; a Siri-style orb with a Gemini network client and Keychain key storage; a compact software-island UI with system music playback observation; SpringBoard icon-style, label-visibility and dock-material hooks; and experimental tab-bar/alert styling hooks for selected Apple apps. This is still an early development source package: it has not yet been compiled successfully in CI or tested on an iPhone 6s, and no tested Debian package has been released.

## Build environment

- Theos
- iOS SDK with iOS 15.0 deployment target
- arm64 architecture
- Rootless package scheme
- Dopamine jailbreak
- Sileo package manager

Build with:

    make package

The package should be generated under `packages/`. A GitHub Actions workflow also builds the rootless package on pushes to `main` and stores the `.deb` as a short-lived workflow artifact when the build succeeds.

## Planned modules

- Lock Screen Studio: draggable clock/date/widget preview, clock size/width/height/colour controls and saved layout preferences. Not yet connected to the real Lock Screen.
- Home Screen Studio: icon-style selection, label/large-icon toggles, wallpaper dimming, dock/widget preview and saved preferences. SpringBoard icon appearance, large-icon scaling, label visibility and dock material hooks are present; widgets and App Library remain preview-only. These private-class hooks are experimental and not device-verified.
- Control Centre Studio: paged glass control preview, add-page interaction and tappable preview tiles with saved visual on/off states. These do not toggle the iPhone hardware radios or system settings.
- Dynamic Island: software capsule; tap displays available Now Playing metadata, torch state or charging state; long-press opens the customiser. No media transport buttons or timer/notification activity integration yet.
- Native app UI: experimental UITabBar blur/tint and UIAlertController corner styling in selected Apple apps. Does not restyle every protected system permission sheet.
- Intelligence: animated orb and Gemini generateContent request. User-provided API key is stored in Keychain; responses require internet access. The request targets Gemini 3.8 Flash. No offline language model is bundled.

## Compatibility notes

- iPhone 6s is a notchless 4.7-inch device. The Island must respect the existing status-bar layout and must not assume Dynamic Island hardware.
- iOS 15 does not provide newer Lock Screen widget/editor or Live Activities APIs. FABLE needs custom compatible UI and carefully scoped SpringBoard integration.
- Long-press the simulated Island to open FABLE Customise. From there, open Lock Screen Studio, Home Screen Studio, Control Centre Studio or Apple Intelligence & Siri.
- Tap the simulated Island to display Now Playing metadata, torch-on status or charging status when available. This is an information display, not a full set of playback controls or Live Activities.
- Preference values are saved, but the preview studios do not yet apply all their settings to native SpringBoard surfaces.
- Glass panels use UIKit's actual UIBlurEffect backdrop material plus tint and edge highlights. This is genuine system blur, but it is not Apple's proprietary future iOS 27 material implementation. Blur must be used selectively because the iPhone 6s has limited memory and GPU resources.
- Private SpringBoard APIs are version-sensitive. Every hook must be validated on the target iOS build before release.

## Recovery

Test with a known recovery path and keep a way to disable or uninstall the tweak if SpringBoard fails to launch. Back up the device before installing experimental builds.
