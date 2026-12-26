//
//  UVCMultipleIntControl.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/20/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation

public final class UVCMultipleIntControl: UVCControl {
    public var minimum1: Int = 0
    public var minimum2: Int = 0
    public var maximum1: Int = 0
    public var maximum2: Int = 0
    public var defaultValue1: Int = 0
    public var defaultValue2: Int = 0
    public var resolution1: Int = 0
    public var resolution2: Int = 0

    public var current1: Int {
        get {
            return _current1
        }
        set {
            if set1(newValue) {
                _current1 = newValue
            }
        }
    }

    public var current2: Int {
        get {
            return _current2
        }
        set {
            if set2(newValue) {
                _current2 = newValue
            }
        }
    }

    private var _current1: Int = 0
    private var _current2: Int = 0

    override init(_ interface: USBInterfacePointer, _ uvcSize: Int,
                  _ uvcSelector: Selector, _ uvcUnit: Int, _ uvcInterface: Int) {
        super.init(interface, uvcSize, uvcSelector, uvcUnit, uvcInterface)
        configure()
    }

    private func set1(_ val1: Int) -> Bool {
        let newValue = ((val1*3600) << 32) | ((_current2*3600) & 0xFFFF_FFFF)
        return setData(value: newValue, length: uvcSize)
    }

    private func set2(_ val2: Int) -> Bool {
        let newValue = ((_current1*3600) << 32) | ((val2*3600) & 0xFFFF_FFFF)
        return setData(value: newValue, length: uvcSize)
    }

    private func configure() {
        updateIsCapable()

        if isCapable {
            updateMinimum()
            updateDefault()
            updateMaximum()
            updateCurrent()
            updateResolution()
        }
    }

    /// The reply holds two signed 32-bit values in arc seconds: the second axis in the low half
    func splitValue(_ value: Int) -> (Int, Int) {
        let high = Int32(truncatingIfNeeded: value >> 32)
        let low = Int32(truncatingIfNeeded: value)
        // The callers expect (high, low)
        return (Int(high) / 3600, Int(low) / 3600)
    }

    func updateCurrent() {
        let currentValue = getDataFor(type: .getCurrent, length: uvcSize)
        let splitted = splitValue(currentValue)
        _current1 = splitted.0
        _current2 = splitted.1
    }

    func updateMinimum() {
        let minimum = getDataFor(type: .getMinimum, length: uvcSize)
        let splitted = splitValue(minimum)
        minimum1 = splitted.0
        minimum2 = splitted.1
    }

    func updateMaximum() {
        let maximum = getDataFor(type: .getMaximum, length: uvcSize)
        let splitted = splitValue(maximum)
        maximum1 = splitted.0
        maximum2 = splitted.1
    }

    func updateDefault() {
        let defaultValue = getDataFor(type: .getDefault, length: uvcSize)
        let splitted = splitValue(defaultValue)
        defaultValue1 = splitted.0
        defaultValue2 = splitted.1
    }

    func updateResolution() {
        let resolution = getDataFor(type: .getRessolution, length: uvcSize)
        let splitted = splitValue(resolution)
        resolution1 = splitted.0
        resolution2 = splitted.1
    }
}
