//
//  bcsdTimeTimeServiceRequestCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/27/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdTimeTimeServiceRequestCharacteristic: bcsd_char_template {
	
	var time_request: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E3B3") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdateNotificationState
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		if (isNotifying) {
			log.v ("Indications enabled")
			self.pConfigured = true
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdateValue
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			//log.v ("Encrypted Data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				log.v ("Decrypted data: \(decryptedData.hexString)")
				let crc = bcsdUtilities.getCRC(decryptedData)
				
				if (crc == 0) {
					log.v ("CRC is good")
					time_request?()
				}
				else {
					log.e ("Bad CRC received: \(String(format: "0x%04X", crc))")
				}
			}
			else {
				log.e ("Decryption failed")
			}
		}
	}
}
