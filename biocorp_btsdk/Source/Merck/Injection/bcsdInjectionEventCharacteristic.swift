//
//  bcsdInjectionEventCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdInjectionEventCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E362") }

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
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					var position = 0
					
					// Read flags
					let (_, eventPresent, _, lastEvent, locked) = pDecodeFlags(decryptedData[position])
					position = position + 1
					
					// Characteristic Is Locked
					if (locked) {
						log.e ("Hmmm... Characteristic Locked")
						self.complete?([ bcsdRawDatum ]())
					}
					else {
						// Read injection event if present.
						if (eventPresent) {		// Has C1 Data
							let (_, _, duid)	= pDecodeHeader(decryptedData, position: position)
							
							if (duid == pExpectedDUID) {
								log.v ("Got DUID '\(duid)' as expected.  Keep it")
								pAddRawEntry(decryptedData, stripCRC: true)
								self.setExpectedDUID(duid + 1)
								self.received?(true)
							}
							else {
								if (duid > pExpectedDUID) {
									log.w ("Got DUID '\(duid)' that is greater than DUID '\(pExpectedDUID)'.  Have to go ask for older ones")
									self.received?(false)
								}
								else {
									log.w ("Got DUID '\(duid)' that is less than DUID '\(pExpectedDUID)'.  I must have already received this - ignore")
								}
							}
							
							if (lastEvent) {
								log.v ("Last Event - all done")
								self.complete?(pRawData)
							}
						}
						else {
							log.v("Empty Injection - all done")
							self.complete?(pRawData)
						}
					}
				}
				else {
					log.e ("Uh-oh.  Bad CRC: \(String(format:"0x%04X", crc))")
					self.failed?()
				}
			}
			else {
				log.e ("Decryption failed")
				self.failed?()
			}
		}
		else {
			log.e ("No data given")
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
			self.pConfigured = true
		}
	}
}
