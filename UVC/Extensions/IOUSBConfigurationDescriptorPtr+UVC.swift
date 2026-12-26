//
//  IOUSBConfigurationDescriptorPtr+UVC.swift
//  UVCMate
//
//  Created by Itay Brenner on 7/20/20.
//  Copyright © 2020 Itaysoft. All rights reserved.
//

import Foundation
import IOKit

extension IOUSBConfigurationDescriptorPtr {
    func proccessDescriptor() -> UVCDescriptor {
        let total = Int(UInt16(littleEndian: pointee.wTotalLength))
        let bytes = UnsafeRawPointer(self).assumingMemoryBound(to: UInt8.self)

        var processingUnitID = -1
        var cameraTerminalID = -1
        var interfaceID = -1
        var inVideoControl = false
        var offset = 0

        // Never read past the descriptor, and stop on a length that would not advance
        while offset + 2 <= total {
            let length = Int(bytes[offset])
            guard length >= 2, offset + length <= total else { break }
            let type = Int(bytes[offset + 1])

            if type == Int(kUSBInterfaceDesc), length >= 9 {
                inVideoControl = Int(bytes[offset + 5]) == Int(UVCConstants.classVideo)
                    && Int(bytes[offset + 6]) == Int(UVCConstants.subclassVideoControl)
                if inVideoControl { interfaceID = Int(bytes[offset + 2]) }
            } else if inVideoControl, type == Int(UVCConstants.descriptorTypeInterface), length >= 4 {
                switch UVCConstants.DescriptorSubtype(rawValue: bytes[offset + 2]) {
                case .processingUnit:
                    processingUnitID = Int(bytes[offset + 3])
                case .inputTerminal:
                    cameraTerminalID = Int(bytes[offset + 3])
                default:
                    break
                }
            }
            offset += length
        }

        return UVCDescriptor(processingUnitID: processingUnitID,
                             cameraTerminalID: cameraTerminalID,
                             interfaceID: interfaceID)
    }
}
