<div align="center">

<img src="UVCMate/Resources/Assets.xcassets/AppIcon.appiconset/UVCMate%20256.png" width="128" alt="UVCMate icon">

# UVCMate

**Your webcam, framed and tuned from the menu bar.**

macOS 13+ · Free and open source · by **Codem**

Author: Jan Coppens, Belgium

[**Download the latest release**](https://github.com/Codem-bv/UVCMate/releases/latest)

</div>

---

Look your best on every video call. UVCMate puts your webcam's hidden controls one click away: get the **perfect frame** with zoom, pan and tilt, fix the lighting, save it as a profile and forget about it.

Because UVCMate changes settings on the camera itself, your look carries over to Zoom, Teams, Meet, FaceTime and other apps using that camera.

## See the difference

Your webcam's default settings don't always deliver the best image. The framing might be too wide, your face might appear too small, or the exposure and lighting might not be ideal.

UVCMate gives you control over your webcam's image, allowing you to adjust framing, exposure and other camera settings to get the result you want.

Here's an example of the difference: the same webcam before and after applying adjustments with UVCMate.

| Before UVCMate | After UVCMate |
|---|---|
| ![Webcam before applying UVCMate](docs/photos/webcam-before.png) | ![Webcam after applying UVCMate](docs/photos/webcam-after.png) |
| The webcam's original view, using its default framing and image settings. | A closer, better-framed view after adjusting the webcam with UVCMate. |

*Example images illustrating how webcam framing and image appearance can be improved using UVCMate. Results depend on your webcam and the adjustments you apply.*


## Perfect frame for your next call

1. Click the UVCMate icon in the menu bar to see a live preview.
2. Open **Lens Controls** and zoom, pan and tilt until you're centred.
3. Open **Image Adjustments** to set exposure, white balance and colour.
4. Open **Profiles** and choose **Save Current Profile…**, for example "Meetings".

## Features

- **Live preview** in widescreen, with selectable quality and mirroring
- **Framing** with zoom, pan, tilt and focus
- **Image control** over exposure, gain, brightness, contrast, saturation, sharpness, white balance and more
- **Low-light compensation** for darker rooms
- **Profiles** you can save, rename, update and apply in one click
- **Automatic setup** with a startup profile and open at login
- **Settings that stick**, reapplied after sleep or replugging the camera
- **Native macOS design** that follows light and dark mode
- **No in-app updater**, and settings are stored on your Mac

Available controls depend on what your camera supports.

<p align="center">
<a href="docs/screenshots/imageadjustments.png"><img src="docs/screenshots/imageadjustments.png" width="32%" alt="UVCMate image adjustments"></a>
<a href="docs/screenshots/lenscontrols.png"><img src="docs/screenshots/lenscontrols.png" width="32%" alt="UVCMate lens controls"></a>
<a href="docs/screenshots/profiles.png"><img src="docs/screenshots/profiles.png" width="32%" alt="UVCMate profiles"></a>
</p>

## Compatibility

**macOS:** 13 Ventura or later.

**Cameras:** external USB webcams that follow the **UVC** (USB Video Class) standard, which covers most USB webcams.

| Camera | Status |
|---|---|
| Samsung SlimFit Cam | Tested |
| Other UVC webcams | Expected to work; features vary |
| Built-in Mac cameras | Not supported |

Does your camera work? [Let us know](https://github.com/Codem-bv/UVCMate/issues).

## Install

1. Download the DMG from [Releases](https://github.com/Codem-bv/UVCMate/releases/latest).
2. Drag **UVCMate** to **Applications** and open it.
3. UVCMate is not yet notarized by Apple. If macOS blocks it, go to **System Settings > Privacy & Security** and click **Open Anyway**.
4. Allow camera access when asked.

## Build from source

```sh
git clone https://github.com/Codem-bv/UVCMate.git
cd UVCMate
open UVCMate.xcodeproj
```

Select your team under **Signing & Capabilities**, then press **⌘R**.

## Feedback and contact

Have a question, feedback or an idea for a new feature?

We'd love to hear from you!

**Email:** [UVCMate@codem.be](mailto:UVCMate@codem.be)

## Credits and license

Made by **Codem**. Author: Jan Coppens, Belgium.

Based on [CameraController](https://github.com/itaybre/CameraController) by Itay Brenner and contributors, and modified by Codem in December 2026. See the [changelog](CHANGELOG.md).

Released under the [GNU GPL v3.0](LICENSE).
