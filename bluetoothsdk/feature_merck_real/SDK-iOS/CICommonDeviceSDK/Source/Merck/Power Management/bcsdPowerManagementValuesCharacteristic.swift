//
//  bcsdPowerManagementValuesCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdPowerManagementValuesCharacteristic: bcsd_char_template {

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E341") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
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
				pAddRawEntry(decryptedData, stripCRC: false)

				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					let powerManagementFlags	= decryptedData[0]
					let lowBattery				= powerManagementFlags & 0x1 == 1 ? true : false
					let batteryCharging			= (powerManagementFlags >> 1) & 0x1 == 1 ? true : false
					let chargerPlugged			= (powerManagementFlags >> 2) & 0x1 == 1 ? true : false
					let batteryFull				= (powerManagementFlags >> 3) & 0x1 == 1 ? true : false
					let batteryLevelPresent		= (powerManagementFlags >> 4) & 0x1 == 1 ? true : false
					
					var batteryLevel: Int = 0
					if batteryLevelPresent {
						batteryLevel = Int(decryptedData[1])
					}
					
					pAttributes["Battery Low"] = "\(lowBattery)"
					pAttributes["Battery Charging"] = "\(batteryCharging)"
					pAttributes["Charger Plugged"] = "\(chargerPlugged)"
					pAttributes["Battery Full"] = "\(batteryFull)"
					pAttributes["Battery Level"] = "\(batteryLevel)"
				}
				else {
					log.e ("Uh-oh.  Bad CRC: \(String(format:"0x%04X", crc))")
					self.failed?()
					return
				}
			}
			else {
				log.e ("Decryption failed")
				self.failed?()
				return
			}
		}
		else {
			log.e ("No data given")
			self.failed?()
			return
		}
		
		self.mConfigured = true
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		if (isNotifying) {
			log.v ("Indications enabled")
			self.read()
		}
	}
}
