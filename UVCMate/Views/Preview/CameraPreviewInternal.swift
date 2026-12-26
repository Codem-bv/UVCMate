//
//  CameraPrreviewInternal.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/21/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import Cocoa
import AVFoundation

final class CameraPreviewInternal: NSView {
    var captureDevice: AVCaptureDevice?
    private var captureSession: AVCaptureSession
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var captureInput: AVCaptureInput?
    /// False once the popup is closed, so no retry restarts the camera
    private var shouldRun = true
    /// Only used on sessionQueue after init
    private var quality = UserSettings.shared.previewQuality
    private let sessionQueue = DispatchQueue(label: "CameraPreview.session")

    init(frame frameRect: NSRect, device: AVCaptureDevice?) {
        captureDevice = device
        captureSession = AVCaptureSession()

        super.init(frame: frameRect)
        wantsLayer = true

        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspect

        start(device)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(sessionFailed(_:)),
                                               name: .AVCaptureSessionRuntimeError,
                                               object: captureSession)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(windowClosed),
                                               name: .windowClose,
                                               object: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func layout() {
        super.layout()
        previewLayer.frame = bounds
        // Added on every pass: SwiftUI can replace the backing layer
        layer?.addSublayer(previewLayer)
    }

    func stopRunning() {
        sessionQueue.async { [weak self, captureSession] in
            self?.shouldRun = false
            if captureSession.isRunning {
                captureSession.stopRunning()
            }
        }
    }

    /// A camera that is busy or still waking can fail to start, so check and rebuild
    private func verify(attempt: Int) {
        sessionQueue.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self, self.shouldRun, !self.captureSession.isRunning else { return }
            print("Camera preview: not running, retry \(attempt)")
            self.configureDevice(self.captureDevice)
            self.run()
            if attempt < 3 {
                self.verify(attempt: attempt + 1)
            }
        }
    }

    @objc
    private func sessionFailed(_ notification: Notification) {
        let error = notification.userInfo?[AVCaptureSessionErrorKey]
        print("Camera preview: \(String(describing: error))")
        verify(attempt: 1)
    }

    func updateQuality(_ quality: PreviewQuality) {
        sessionQueue.async { [weak self] in
            guard let self = self, self.quality != quality else { return }
            self.quality = quality
            self.captureSession.stopRunning()
            self.run()
        }
    }

    func updateCamera(_ cam: AVCaptureDevice?) {
        if captureDevice != cam {
            captureDevice = cam
            start(cam)
        }
    }

    private func start(_ device: AVCaptureDevice?) {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            self.configureDevice(device)
            self.run()
            self.verify(attempt: 1)
        }
    }

    private func run() {
        guard let device = (captureInput as? AVCaptureDeviceInput)?.device,
              !captureSession.isRunning else { return }
        // Locking the configuration keeps device.activeFormat
        let locked = (try? device.lockForConfiguration()) != nil
        // Set while locked, so starting the session does not replace the format
        if locked, let format = quality.format(for: device) {
            device.activeFormat = format
            // Use the camera's own duration values: computed ones can raise an exception
            if let range = format.videoSupportedFrameRateRanges.max(by: { $0.maxFrameRate < $1.maxFrameRate }) {
                device.activeVideoMinFrameDuration = range.minFrameDuration
            }
        }
        captureSession.startRunning()
        if locked {
            device.unlockForConfiguration()
        }
    }

    private func configureDevice(_ device: AVCaptureDevice?) {
        captureSession.stopRunning()
        if let input = captureInput {
            captureSession.removeInput(input)
            captureInput = nil
        }

        guard let device = device else {
            print("Camera preview: no camera selected")
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            guard captureSession.canAddInput(input) else {
                print("Camera preview: cannot use \(device.localizedName)")
                return
            }
            captureSession.addInput(input)
            captureInput = input
        } catch {
            print("Camera preview: \(error)")
        }
    }

    @objc
    func windowClosed() {
        stopRunning()
    }

}

extension CameraPreviewInternal {
    /// Lets the detached popup be dragged by its picture
    override public func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        window?.performDrag(with: event)
    }
}
