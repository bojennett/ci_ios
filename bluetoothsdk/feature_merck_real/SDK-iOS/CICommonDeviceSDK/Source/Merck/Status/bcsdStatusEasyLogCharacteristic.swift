//
//  bcsdStatusEasyLogCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/7/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsdStatusEasyLogCharacteristic: bcsd_char_template {

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E3A1") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			//log.v ("Encrypted Data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data)
			
			if let decryptedData = decryptedData {
				pAddRawEntry(decryptedData, stripCRC: false)
				
				log.v ("Decrypted data: \(decryptedData.hexString)")
				let crc = bcsdUtilities.getCRC(decryptedData)
				
				if (crc == 0) {
					self.mConfigured = true
					// [ 29 00 05 00 01 13 02 00 5A BB ]
					var position = 0

					// Read flags.
					let flags0							= decryptedData[position]
					let temperaturePresent				= ((flags0 & 0x01) != 0)
					let mountingIDPresent				= ((flags0 & 0x02) != 0)
					
					position = position + 1
					
					// No upper flags at this time
					
					position = position + 1
					
					let permissions0					= decryptedData[position]
					let iasWritable						= ((permissions0 & 0x01) != 0)
					let calibrationCanBeStarted			= ((permissions0 & 0x02) != 0)
					let deviceBodyMounting				= ((permissions0 & 0x04) != 0)
					
					position = position + 1
					
					// No upper permissions at this time
					
					position = position + 1
					
					let internalState					= decryptedData[position]

					var temperature = 0
					if (temperaturePresent) {
						temperature = Int(Int8(bitPattern: UInt8(decryptedData[position])))
						position = position + 1
					}
										
					pAttributes["Temperature Present"]			= "\(temperaturePresent)"
					pAttributes["Mounting ID Present"]			= "\(mountingIDPresent)"
					
					pAttributes["IAS Writeable"]				= "\(iasWritable)"
					pAttributes["Calibration Can Be Started"]	= "\(calibrationCanBeStarted)"
					pAttributes["Device Body Mounting"]			= "\(deviceBodyMounting)"
					
					pAttributes["Internal State"]				= "\(internalState)"
					
					pAttributes["Temperature"]					= "\(temperature)"
				}
				else {
					log.e ("Bad CRC received: \(String(format: "0x%04X", crc))")
					self.failed?()
				}
			}
			else {
				log.e ("Decryption failed")
				self.failed?()
				return
			}
		}
		else {
			log.e ("No data received")
			self.failed?()
		}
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
