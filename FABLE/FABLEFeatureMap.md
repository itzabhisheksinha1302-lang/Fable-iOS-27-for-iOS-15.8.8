# FABLE feature implementation map

This file distinguishes reusable UI modules from system integrations. A module existing in source does not mean the matching iOS feature is already hooked into SpringBoard. The icon, label, dock and wallpaper dim hooks are now connected to SpringBoard, but remain unverified on the target iPhone 6s.

| Feature | Source status | System integration status |
|---|---|---|
| Glass material helper | Implemented with UIKit blur and highlight layer | Used by FABLE panels |
| Main customiser | Implemented; stores preference values | Opens from a long-press on the software island |
| Lock Screen Studio | Preview editor with draggable clock/date/widget placeholders and sliders | Not yet hooked into the real Lock Screen |
| Control Centre Studio | Paged glass control layout, add-page UI and saved tile states | Not yet hooked into native Control Centre; Torch tile can toggle the device LED; remaining tiles are visual previews |
| Gemini interface | Siri-style orb, prompt and online Gemini request | Opens from customiser; requires user's own API key and internet |
| Gemini key storage | iOS Keychain helper | Implemented |
| Dynamic Island | Compact software capsule; listens for system music playback and Now Playing changes; tap displays media metadata, torch state or charging state | SpringBoard overlay with touch passthrough; no timer/notification Live Activities or playback transport controls |
| Native app tab bars | UITabBar appearance hook for selected Apple apps | Experimental; must be tested per app |
| App alert appearance | UIAlertController corner/border styling | Does not restyle every protected system permission prompt |
| Home Screen icon styling | Glass icon overlay, tint mode, large-icon scaling and hide-label preference | SpringBoard hooks on SBIconView, SBIconLabelView; preference refresh notification; experimental and needs device testing |\n| Home Screen dock | UIKit glass material dock surface | SBDockView hook; experimental and needs device testing |\n| Wallpaper dimming | Saved dim level and enable/disable controls | SBWallpaperEffectView overlay; experimental and needs device testing |\n| Home Screen widgets and App Library | Preview toggles only | Not implemented |
| Real Lock Screen notifications/widgets/depth | Not implemented | Not implemented |
| Custom control actions and resizable Control Centre tiles | Not implemented | Not implemented |
| iPhone X gesture navigation and keyboard replacement | Not implemented | Not implemented |
| Full SpringBoard settings bundle | Not implemented | Not implemented |

## Gemini
FABLE sends the prompt to Google's Gemini generateContent endpoint. The user supplies their own API key, stored using iOS Keychain. The request requires network access. No offline model is bundled.

## Safety and stability
Private system classes and protected system interfaces require device-specific hooks. Do not treat the preview controllers as replacements for native SpringBoard interfaces. Test on a recoverable device state before enabling additional hooks.
