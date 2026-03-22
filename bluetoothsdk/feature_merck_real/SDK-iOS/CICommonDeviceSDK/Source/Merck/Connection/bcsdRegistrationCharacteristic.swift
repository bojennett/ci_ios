//
//  bcsdRegistrationCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdRegistrationCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E302") }
	
	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func sendRegistration() {
		var data	= Data()
		data.append(0x00) // 128 bits key type.
		data.append(0x01) // Bluetooth address privacy enabled
		
		if let key = bcsdUtilities.generateKey() {
			data.append(contentsOf: key) // 128 bits key.
			
			let crc = bcsdUtilities.getCRC(data)
			let crcData	= ciUtilities.toLittleEndianData(crc)
			data.append(contentsOf: crcData)
			
			if let peripheral = pPeripheral, let characteristic = pCharacteristic {
				log.v ("Send key: \(Data(key).hexString)")
				log.v ("Total send data is: \(data.hexString)")
				DispatchQueue.main.async { peripheral.writeValue(data, for: characteristic, type: .withoutResponse) }
			}
			else {
				log.e ("characteristic or peripheral is nil")
				self.failed?()
			}
		}
		else {
			log.e ("Cannot generate a security key")
			self.failed?()
		}
	}
}
