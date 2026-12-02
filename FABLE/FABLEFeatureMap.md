# FABLE feature implementation map

This file distinguishes reusable UI modules from system integrations. A module existing in source does not mean the matching iOS feature is already hooked into SpringBoard.

| Feature | Source status | System integration status |
|---|---|---|
| Glass material helper | Implemented with UIKit blur and highlight layer | Used by FABLE panels |
| Main customiser | Implemented; stores preference values | Opens from a long-press on the software island |
| Lock Screen Studio | Preview editor with draggable clock/date/widget placeholders and sliders | Not yet hooked into the real Lock Screen |
| Control Centre Studio | Paged glass control layout and add-page UI | Not yet hooked into Control Centre; tiles are visual placeholders |
| Gemini interface | Siri-style orb, prompt and online Gemini request | Opens from customiser; requires user's own API key and internet |
| Gemini key storage | iOS Keychain helper | Implemented |
| Dynamic Island | Compact software capsule and expandable presentation | Not connected to Now Playing, torch, timer, charging or notifications |
| Native app tab bars | UITabBar appearance hook for selected Apple apps | Experimental; must be tested per app |
| App alert appearance | UIAlertController corner/border styling | Does not restyle every protected system permission prompt |
| Home Screen icons, widgets, dock, App Library | Not implemented | Not implemented |
| Real Lock Screen notifications/widgets/depth | Not implemented | Not implemented |
| Custom control actions and resizable Control Centre tiles | Not implemented | Not implemented |
| iPhone X gesture navigation and keyboard replacement | Not implemented | Not implemented |
| Full SpringBoard settings bundle | Not implemented | Not implemented |

## Gemini
FABLE sends the prompt to Google's Gemini generateContent endpoint. The user supplies their own API key, stored using iOS Keychain. The request requires network access. No offline model is bundled.

## Safety and stability
Private system classes and protected system interfaces require device-specific hooks. Do not treat the preview controllers as replacements for native SpringBoard interfaces. Test on a recoverable device state before enabling additional hooks.
