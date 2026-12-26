//
//  UVCIntControl.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/20/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation

public final class UVCIntControl: UVCControl {
    public var minimum: Int = 0
    public var maximum: Int = 0
    public var defaultValue: Int = 0
    public var resolution: Int = 0

    public var current: Int {
        get {
            return _current
        }
        set {
            // Normalizes values saved by older versions, e.g. 65472 back to -64
            let value = decode(newValue)
            if setData(value: value, length: uvcSize) {
                _current = value
            }
        }
    }

    private var _current: Int = 0
    private var isSigned = false

    override init(_ interface: USBInterfacePointer, _ uvcSize: Int,
                  _ uvcSelector: Selector, _ uvcUnit: Int, _ uvcInterface: Int) {
        super.init(interface, uvcSize, uvcSelector, uvcUnit, uvcInterface)
        if let selector = uvcSelector as? UVCProcessingUnit {
            isSigned = selector == .brightness || selector == .hue
        } else if let selector = uvcSelector as? UVCCameraTerminal {
            isSigned = selector == .rollAbsolute
        }
        configure()
    }

    /// Signed controls are 2 bytes wide and need sign extension
    private func decode(_ raw: Int) -> Int {
        return isSigned ? Int(Int16(truncatingIfNeeded: raw)) : raw
    }

    /// Updates the cached value from the camera without writing anything back
    public func refresh() {
        if let value = read(type: .getCurrent, length: uvcSize) {
            _current = decode(value)
        }
    }

    private func configure() {
        updateIsCapable()

        if isCapable {
            updateMinimum()
            updateDefault()
            updateMaximum()
            updateResolution()
            _current = getCurrent()

            isCapable = minimum < maximum
        }
    }

    public func getCurrent() -> Int {
        return decode(getDataFor(type: .getCurrent, length: uvcSize))
    }

    func updateMinimum() {
        minimum = decode(getDataFor(type: .getMinimum, length: uvcSize))
    }

    func updateMaximum() {
        maximum = decode(getDataFor(type: .getMaximum, length: uvcSize))
    }

    func updateDefault() {
        defaultValue = decode(getDataFor(type: .getDefault, length: uvcSize))
    }

    func updateResolution() {
        resolution = getDataFor(type: .getRessolution, length: uvcSize)
    }
}
