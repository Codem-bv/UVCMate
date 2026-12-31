## 1.1.4 - 2026-12-31

- Turning Auto off for White Balance now starts from the camera's neutral default. Before, some cameras jumped back to an old value, which could turn the picture blue or orange.
- Clarified: Auto values only update in the popup if the camera reports them.

## 1.1.3 - 2026-12-31

- Settings open in a separate panel, with the app version and copyright. The cog turns blue while it is open.
- Renamed Lens Controls to Lens & Framing.
- Moved Backlight Compensation and Antibanding, now called Anti-Flicker, to Image Adjustments.
- Low-Light Compensation is now a switch, like Backlight Compensation.
- Removed the Camera sync options. Values set by Auto now update while the popup is open.
- Keep profile applied is now Keep settings applied. It restores your latest settings, including changes made after applying a profile, and also detects resets of manual exposure, white balance and focus.

## 1.1.2 - 2026-12-31

- The download is now an optimised release build, without debugging access or build paths.
- Restored support for macOS 13.

## 1.1.1 - 2026-12-30

- Camera Default now resets Low-light compensation: the camera's default, or off if it reports none.

## 1.1.0 - 2026-12-27

- New app icon, and a native webcam icon in the menu bar.
- Save the current profile from the profile list; update and rename saved profiles.
- Added Low-light compensation, saved with profiles.
- Clearer profile list and more space between sections.

## 1.0.0 - 2026-12-26

Changes in **UVCMate** (Codem) compared to [itaybre/CameraController](https://github.com/itaybre/CameraController) at the point it was cloned. December 2026.

## Profiles
- Added **Apply at startup**: apply a chosen profile automatically when the app starts.
- Added **Keep profile applied** (on by default): reapplies the last applied profile after sleep, display wake, replugging or a detected camera reset.
- Profiles now also store hue, auto hue and roll. Older profiles still load.
- Saving under an existing name replaces that profile. Empty names are rejected.
- Settings are written in a fixed order, auto/manual modes first, even if unchanged in the app.
- Profiles are shown as one group, with the delete button before **Apply**.

## Camera detection and control
- Fixed the descriptor being read after its memory was released, which caused hangs and "Unsupported Camera".
- Fixed an endless loop when parsing malformed or unexpected USB descriptors.
- Fixed negative brightness, hue and roll values being read as large positive numbers.
- Fixed negative pan values shifting the tilt value.
- Fixed periodic **Write settings** not sending values to the camera.
- Fixed **Read/Write settings** not running until the camera was switched.
- Periodic reads no longer write values back to the camera.
- Cameras that only support basic auto exposure now work with the Auto checkbox.
- The power line frequency request now uses the correct length.
- **Camera Default** now updates the controls.
- Fixed memory and IOKit resource leaks.
- Removed unused USB controls, so connecting takes fewer requests.

## Camera selection and monitoring
- A supported camera is selected automatically on first launch, and the preferred camera is reselected when replugged.
- Cameras are monitored while the popup is closed, without duplicate listeners or entries.
- The app can no longer be terminated automatically by macOS while idle in the menu bar.

## Preview
- Added a **Video quality** picker (Automatic, 720p, 1080p, 1440p, 2160p, depending on the camera).
- Automatic prefers 1080p, then 720p, for a widescreen picture. The preview matches the picture's shape.
- The camera starts and stops in the background and retries if it fails to start.
- The popup opens below the menu bar icon at its correct height.
- Removed the special mouse cursor over the preview.

## Interface
- Compact layout with expandable rows instead of tabs.
- Native sliders, checkboxes, buttons and dropdowns, following system appearance and Liquid Glass.
- Percentage shown for each slider; VoiceOver labels for sliders and footer buttons.
- Camera picker, Settings and Quit in a bottom bar.
- Equal-width, aligned dropdowns in Settings.
- Fixed slider crashes with a step of zero and stale ranges after switching cameras.

## Application and system
- **Open at login** uses Apple's current login item service; the Helper app was removed.
- Minimum macOS version raised to 13.

## Removed
- In-app updates (Sparkle, update settings and appcast).
- "Move to Applications" prompt.
- SwiftLint build step.
- Unused views, images, preview code and the bridging header.
- Upstream GitHub workflow, issue templates, screenshots and funding file.

## Rebranding
- App renamed to **UVCMate**, developer **Codem**, including project, folders and filenames.
- Bundle identifiers are now `com.codem.*`, so settings are stored in a new location.
- The signing team was cleared.
- Original copyright notices and the GPL-3.0 licence are retained.
