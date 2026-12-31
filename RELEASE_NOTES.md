UVCMate is a macOS menu bar app to control UVC webcam settings. It is a modified version of [CameraController](https://github.com/itaybre/CameraController) by Itay Brenner and contributors, licensed under GPL-3.0.

## New in 1.1.4
- Turning Auto off for White Balance now starts from the camera's neutral default. Before, some cameras jumped back to an old value, which could turn the picture blue or orange.
- Clarified: Auto values only update in the popup if the camera reports them.

## New in 1.1.3
- Settings open in a separate panel, with the app version and copyright. The cog turns blue while it is open.
- Renamed Lens Controls to Lens & Framing.
- Moved Backlight Compensation and Antibanding, now called Anti-Flicker, to Image Adjustments.
- Low-Light Compensation is now a switch, like Backlight Compensation.
- Removed the Camera sync options. Values set by Auto now update while the popup is open.
- Keep profile applied is now Keep settings applied. It restores your latest settings, including changes made after applying a profile, and also detects resets of manual exposure, white balance and focus.

## New in 1.1.2
- Optimised release build, and macOS 13 is supported again.

## New in 1.1.1
- Bugfixes.

## New in 1.1.0
- New app icon, and a webcam icon in the menu bar that fills while the popup is open.
- Save the current profile from the profile list; update and rename saved profiles.
- Low-light compensation (auto exposure priority), saved with profiles.
- Clearer profile list and more space between sections.

## Requirements
macOS 13 or later and a UVC-compatible camera.

## Install
Open the DMG and drag UVCMate to Applications.

This build is not notarized by Apple, so macOS blocks it the first time. Try to open it once, then go to **System Settings > Privacy & Security** and click **Open Anyway**. Only do this if you downloaded it from this page.
