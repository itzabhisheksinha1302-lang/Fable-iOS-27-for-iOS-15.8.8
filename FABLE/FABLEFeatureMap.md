# FABLE feature implementation map

This map distinguishes reusable UI modules from verified system integrations. A source module is not proof that the matching native iOS feature is complete.

| Feature | Source status | System integration status |
|---|---|---|
| Glass material helper | Adaptive UIKit thin-material blur, restrained tint overlay, continuous corner geometry, subtle edge stroke and top sheen | Shared by FABLE panels; visual treatment revised, device rendering still needs validation |
| Main customiser | Preferences and editing controls | Opens from the software island |
| Lock Screen bottom pull sheet | Compact 224pt dark glass sheet with a restrained grabber, three quick-glance cards, pull-up gesture, swipe-down dismissal, tappable Weather and Calendar launch cards, and a live battery percentage/state card | Attached from the Lock Screen date-view hook; its edge gesture now reserves touches from FABLE home-gesture navigation; experimental and requires device testing |
| Lock Screen Studio | Draggable clock/date/widget preview, draggable and pinch-resizable notification stack, adjustable clock size/width/height/colour, Classic/Glass/Bold native clock styling, saved layout and original-style restoration when FABLE is disabled | Long-press on native Lock Screen date/clock view opens the editor; native notification/widget replacement and wallpaper depth segmentation remain pending; hook needs device testing |
| Control Centre Studio | Paged preview with persistent page count; extra pages support user-added Torch, Timer, Brightness and Volume controls; controls can be added and removed; tile shape and layout persist; built-in brightness and volume sliders; Wi-Fi, cellular, Airplane Mode, Bluetooth, Focus, Camera, Mirror and Silent tiles act as system shortcuts rather than fake toggles | Native module-container glass styling hook added but experimental; public iOS APIs do not permit a third-party tweak to directly toggle several protected connectivity and system modes; full native Control Centre replacement remains pending |
| Gemini interface | Dark Siri-inspired glass surface, subdued orb, response panel, prompt field and online Gemini request | Opens from the software island; requires the user's own API key and internet; source redesign only until build/device testing |
| Gemini key storage | iOS Keychain helper | Implemented |
| Dynamic Island | Dark software capsule, subdued Siri orb button, Now Playing metadata with album artwork, torch/charging status, expandable previous/play-pause/next controls, persistent countdown timer, tap-to-expand/collapse and explicit disable/reenable state handling | SpringBoard overlay; Siri orb opens the Gemini assistant; music controls use the system music player; countdown end time is saved and restored after SpringBoard restarts; Live Activities integration pending |
| Native app tab bars | UITabBar blur/tint, rounded border, spring tap and lens highlight; independent AppTabBarGlassEnabled setting | Experimental for selected Apple apps; original appearance is restored when disabled |
| Keyboard glass | Per-key translucent rounded glass overlays in supported iOS keyboard windows; independently toggleable | Hook now runs in SpringBoard (where iOS 15 hosts the keyboard) and selected Apple apps; detection remains experimental and key layout/input behavior remain native |
| App alert appearance | UIAlertController corner and border styling with independent AppAlertGlassEnabled setting; captures and restores the prior layer appearance when disabled | Does not restyle every protected permission prompt; styling is limited to ordinary app alert controllers |
| Home Screen icons | Restrained clear/tinted/dark overlays, modest scaling and hide labels | SpringBoard hooks; experimental, device testing pending |
| Home Screen dock | Glass surface and saved enable preference | SBDockView hook; experimental, device testing pending |
| Wallpaper dimming | Enable switch and dim level | SBWallpaperEffectView overlay; experimental |
| Home Screen widgets and App Library | Studio preview controls; wallpaper dim preview now dims the wallpaper layer rather than the icons | Native widget and App Library integration pending |
| Lock Screen notifications, widgets and depth effect | Preview concepts only | Native integration pending |
| Custom Control Centre controls | User-addable Torch, Timer, Brightness and Volume tiles on persistent extra pages; Torch/Timer can use large rectangle, small circle or small square layouts; slider controls use wide tiles; page capacity is checked before saving so controls cannot silently overflow the grid | Implemented in FABLE's custom panel; arbitrary resizing and native Control Centre integration pending |
| iPhone X gesture navigation | Bottom-edge swipe-up requests the native app switcher; swipe-down requests dismissal; visible home-indicator-style bar and an enable switch in FABLE Customise | Uses guarded private SpringBoard selectors and is experimental; device testing required; keyboard replacement remains pending |
| Expanded FABLE Customise settings | Added toggles for Dynamic Island, Lock Screen pull sheet, Control Centre glass, large icons, hidden labels and glass dock; preferences are loaded and saved in the shared domain | Opens from FABLE island long-press; still a modal customiser, not a native Settings.app preference pane |
| Full Settings preference pane | Not implemented | Pending |

## Visual redesign pass (branch: `fable-visual-redesign`)

The current redesign pass updates the shared glass material, dark Siri/assistant surface, Dynamic Island state handling, Lock Screen pull sheet, Lock Screen/Home Screen previews, Control Centre editor surfaces, app tab-bar lens and keyboard key overlays. These are source-level changes. A successful rootless package build and on-device validation are still required; native widgets, wallpaper depth segmentation and protected Control Centre toggles remain platform-limited.

## Gemini
FABLE sends prompts to Google's Gemini generateContent endpoint. The user supplies their own API key, stored using iOS Keychain. Requests require internet access; no offline model is bundled.

## Compatibility
The target is an arm64 iPhone 6s running iOS 15.8.8. Newer iOS framework effects must be recreated with compatible UIKit techniques. The Dynamic Island is a software capsule, not a hardware feature on this device.

## Testing
Private SpringBoard classes and app-specific UI hooks are version-sensitive. All system hooks remain experimental until a successful package build and device testing. Keep a recoverable device state before testing.
