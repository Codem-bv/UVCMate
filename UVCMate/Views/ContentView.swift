//
//  ContentView.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/19/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import SwiftUI
import Combine
import AVFoundation

struct ContentView: View {
    @ObservedObject var manager = DevicesManager.shared
    @ObservedObject var settings = UserSettings.shared
    @State var currentSection: Int?

    var body: some View {
        VStack(spacing: Constants.Style.spacing) {
            cameraPreview()
                .animation(nil, value: currentSection)

            VStack(spacing: 0) {
                row("Image Adjustments", "slider.horizontal.3", 0)
                row("Lens & Framing", "camera.aperture", 1)
                row("Profiles", "bookmark", 2)
            }

            if currentSection == 3 {
                // A panel of its own, set apart from the camera sections above
                VStack(spacing: Constants.Style.spacing) {
                    SectionTitle(title: "Settings",
                                 image: Image(systemName: "gearshape"))
                    Divider()
                    settingsView()
                }
                .padding(10)
                .background(Color.primary.opacity(0.06))
                .outlined()
                .padding(.top, 14)
            }

            footer().padding(.top, 10)
        }
        .font(.system(size: 13))
        .controlSize(.small)
        .frame(width: contentWidth)
        .padding(Constants.Style.margin)
        .fixedSize()
        // Runs only while the popup is open, because closing it releases this view
        .onReceive(refresh) { _ in
            manager.selectedDevice?.readAutoValues()
        }
    }

    private let refresh = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    @ViewBuilder
    private func row(_ title: String, _ icon: String, _ section: Int) -> some View {
        MenuRow(title: title, icon: icon, section: section, selection: $currentSection)
        if currentSection == section {
            settingsView().padding(.vertical, 8)
        }
    }

    private func footer() -> some View {
        HStack(spacing: 8) {
            Menu {
                Picker("Camera", selection: $manager.selectedDevice) {
                    ForEach(manager.devices, id: \.self) { device in
                        Text(device.name).tag(device as CaptureDevice?)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } label: {
                Text(manager.selectedDevice?.name ?? "Select Camera")
            }
            .menuStyle(.button)
            .buttonStyle(.bordered)
            .controlSize(.large)
            .roundedShape(circle: false)
            .fixedSize()
            .accessibilityLabel("Camera")

            Spacer()

            footerButton("Settings", "gearshape", active: currentSection == 3) {
                currentSection = currentSection == 3 ? nil : 3
            }
            footerButton("Quit UVCMate", "power") {
                NSApplication.shared.terminate(nil)
            }
        }
    }

    private func footerButton(_ title: String, _ icon: String, active: Bool = false,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .frame(width: 16, height: 16)
        }
        .filled(active)
        .controlSize(.large)
        .roundedShape(circle: true)
        .help(title)
        .accessibilityLabel(title)
    }

    private var contentWidth: CGFloat {
        settings.cameraPreviewSize.getWidth() * 0.72 - Constants.Style.margin * 2
    }

    /// Height divided by width of the picture the selected camera delivers
    private var previewRatio: CGFloat {
        guard let device = manager.selectedDevice?.avDevice else {
            return 9 / 16
        }
        let format = settings.previewQuality.format(for: device) ?? device.activeFormat
        let size = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
        guard size.width > 0, size.height > 0 else {
            return 9 / 16
        }
        return CGFloat(size.height) / CGFloat(size.width)
    }

    @ViewBuilder
    func cameraPreview() -> some View {
        let height = contentWidth * previewRatio
        if settings.cameraPreviewSize == .disabled {
            EmptyView()
        } else if $manager.selectedDevice.wrappedValue != nil {
            CameraPreview(captureDevice: $manager.selectedDevice,
                          quality: settings.previewQuality)
                .frame(width: contentWidth, height: height)
                .scaleEffect(CGSize(width: settings.mirrorPreview ? -1 : 1, height: 1))
                .outlined()
        } else {
            Image(systemName: "video.slash")
                .font(.largeTitle)
                .foregroundColor(.secondary)
                .frame(width: contentWidth, height: height)
                .background(Color.primary.opacity(0.04))
                .outlined()
        }
    }

    @ViewBuilder
    func settingsView() -> some View {
        SettingsView(
            captureDevice: $manager.selectedDevice,
            currentSection: $currentSection
        )
    }
}

private extension View {
    /// Fills the button blue while what it opens is showing
    @ViewBuilder
    func filled(_ active: Bool) -> some View {
        if active {
            buttonStyle(.borderedProminent).tint(.blue)
        } else {
            buttonStyle(.bordered)
        }
    }

    /// Circle and capsule button shapes need macOS 14, older versions keep the default
    @ViewBuilder
    func roundedShape(circle: Bool) -> some View {
        if #available(macOS 14.0, *) {
            buttonBorderShape(circle ? .circle : .capsule)
        } else {
            self
        }
    }
}
