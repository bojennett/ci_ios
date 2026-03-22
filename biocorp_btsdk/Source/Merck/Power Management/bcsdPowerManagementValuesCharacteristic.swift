//
//  bcsdPowerManagementValuesCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdPowerManagementValuesCharacteristic: bcsd_char_template {

	var battery: ((_ raw_data: [ bcsdRawDatum ], _ charger_plugged: Bool, _ charging: Bool, _ low_battery: Bool, _ full_battery: Bool)->())?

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
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				pRawData.removeAll()	// We only care about the last one
				pAddRawEntry(decryptedData, stripCRC: false)

				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					let powerManagementFlags	= decryptedData[0]
					let lowBattery				= powerManagementFlags & 0x1 == 1 ? true : false
					let batteryCharging			= (powerManagementFlags >> 1) & 0x1 == 1 ? true : false
					let chargerPlugged			= (powerManagementFlags >> 2) & 0x1 == 1 ? true : false
					let batteryFull				= (powerManagementFlags >> 3) & 0x1 == 1 ? true : false

					// Battery level cannot be trusted apparently, so don't decode or send it
					//let batteryLevelPresent		= (powerManagementFlags >> 4) & 0x1 == 1 ? true : false
					
					//var batteryLevel: Int = 0
					//if batteryLevelPresent {
					//	batteryLevel = Int(decryptedData[1])
					//}
					
					self.battery?( pRawData, chargerPlugged, batteryCharging, lowBattery, batteryFull)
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
		
		if (self.pConfigured == false) { log.v ("Configured") }
		self.pConfigured = true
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
