//
//  PreviewSizeSettings.swift
//  UVCMate
//
//  Created by Itay Brenner on 18/6/23.
//  Copyright © 2023 Itaysoft. All rights reserved.
//

import Foundation
import AVFoundation

enum PreviewSizeSettings: Double {
    case disabled = 0
    case small = 400
    case medium = 480
    case large = 640
    case extraLarge = 720

    func getWidth() -> Double {
        return max(self.rawValue, 400)
    }
}

/// Resolution of the preview. Automatic picks 1080p, or else 720p, so it starts widescreen.
enum PreviewQuality: Int, CaseIterable {
    case automatic = 0
    case hd720 = 720
    case hd1080 = 1080
    case qhd = 1440
    case uhd = 2160

    var title: String {
        self == .automatic ? "Automatic" : "\(rawValue)p"
    }

    /// The 16:9 format of this height with the highest frame rate, nil if unsupported
    func format(for device: AVCaptureDevice) -> AVCaptureDevice.Format? {
        if self == .automatic {
            return PreviewQuality.hd1080.format(for: device) ?? PreviewQuality.hd720.format(for: device)
        }

        let matches = device.formats.filter {
            let size = CMVideoFormatDescriptionGetDimensions($0.formatDescription)
            return Int(size.height) == rawValue && Int(size.width) == rawValue * 16 / 9
        }
        func fps(_ format: AVCaptureDevice.Format) -> Double {
            format.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() ?? 0
        }
        return matches.max { fps($0) < fps($1) }
    }
}
