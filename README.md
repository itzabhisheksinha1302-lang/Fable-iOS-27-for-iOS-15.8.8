# FABLE iOS 27

A rootless jailbreak tweak project recreating selected iOS 27-inspired interfaces on iOS 15.8.8, targeting the arm64 iPhone 6s and Dopamine/Sileo.

## Current build status

- GitHub Actions has successfully compiled, packaged and uploaded a rootless Debian package for the current main-branch source.
- The workflow artifact is a build output, not a device-tested release.
- The tweak has **not** yet been verified on a physical iPhone 6s running iOS 15.8.8. SpringBoard hooks and private-class integrations remain experimental.
- The project uses UIKit blur, tint, borders and animation to create a real backdrop-blur glass appearance compatible with iOS 15. It does not contain Apple's proprietary future iOS 27 material or frameworks.

## Implemented source modules

- **Lock Screen Studio:** draggable clock/date/widget preview, draggable notification-stack preview, clock size/width/height/colour controls, Classic/Glass/Bold styling and saved layout preferences. A long-press hook on the native Lock Screen date view attempts to open the editor. Native notification replacement, real widget hosting and wallpaper depth segmentation are still pending.
- **Home Screen Studio:** Normal/Tinted/Glass/Dark icon modes, large-icon and label controls, wallpaper dimming and a separate glass-dock preference. Experimental SpringBoard hooks apply selected icon, label, wallpaper and dock treatments. Native widgets and App Library integration remain pending.
- **Control Centre Studio:** paged glass panel, persistent additional pages, user-addable Torch/Timer/Brightness/Volume controls on custom pages, saved page/control selections, working brightness and volume controls, and torch/timer actions. Most stock-radio tiles are visual previews; native Control Centre replacement and resizable tile shapes remain pending.
- **Dynamic Island:** notchless-device software capsule positioned below the status bar; Now Playing title/artist/artwork; expandable previous/play-pause/next controls; torch/charging status; and a countdown timer whose end time is saved and restored after SpringBoard restarts. This is an overlay, not hardware Dynamic Island or Apple's Live Activities framework.
- **Apple Intelligence & Siri:** Siri-style orb and Gemini online request UI. The user supplies their own API key, stored in iOS Keychain. Network access is required for responses; no offline language model is bundled.
- **Native app styling:** experimental UITabBar blur/tint and UIAlertController corner/border styling for selected Apple apps. Protected system permission sheets are not all covered.

## Build

Requirements: Theos and an iOS SDK, arm64 target, iOS 15.0 deployment target, rootless package scheme, and a Dopamine-compatible rootless jailbreak environment.

Build locally with:

    make package

The package is generated under packages/. GitHub Actions builds on pushes to main, verifies the .deb, and uploads it as the FABLE-rootless-deb workflow artifact. Workflow artifacts expire; they are not permanent GitHub Releases.

## Compatibility and limitations

- iPhone 6s has a 4.7-inch, notchless display. FABLE's capsule is deliberately a small software overlay and must not assume Dynamic Island hardware.
- iOS 15 does not provide the newer Lock Screen widget/editor system or Live Activities APIs. Those experiences need custom compatible interfaces and carefully scoped integration.
- UIKit UIVisualEffectView blur is used for actual system backdrop blur, with additional tint and highlight layers. This is a genuine blur-based glass treatment, not the proprietary native material from a later iOS release.
- Private SpringBoard classes and app-specific hooks are version-sensitive. Build success does not prove runtime compatibility.
- The iPhone 6s has limited memory and graphics performance; avoid stacking expensive blur surfaces across the entire interface.

## Safe testing

Back up the device first. Keep a reliable way to disable or uninstall the tweak if SpringBoard becomes unstable. Test on the target iOS version before treating any experimental hook as release-ready.