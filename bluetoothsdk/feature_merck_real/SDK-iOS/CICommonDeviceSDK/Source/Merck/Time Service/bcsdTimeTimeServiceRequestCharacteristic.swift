//
//  bcsdTimeTimeServiceRequestCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/27/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsdTimeTimeServiceRequestCharacteristic: bcsd_char_template {
	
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
			self.mConfigured = true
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
			//log.v ("Encrypted data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data)
			
			if let decryptedData = decryptedData {
				pAddRawEntry(decryptedData, stripCRC: true)

				log.v ("Decrypted data: \(decryptedData.hexString)")
			}
		}
	}
}
