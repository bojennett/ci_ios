//
//  bcsdErrorEventCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdErrorEventCharacteristic: bcsd_char_template {
	
	var error: ((_ timeStamp: Int, _ eventCode: Int)->())?
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E382") }
			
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
					var position				= 0

					// Read flags
					let (_, eventPresent, _, lastEvent, _) = pDecodeFlags(decryptedData[position])
					position					= position + 1					
					
					if (eventPresent) {		// Has C1 Data
						let (_, _, duid)	= pDecodeHeader(decryptedData, position: position)
						position			= position + 10
						
						if (duid == pExpectedDUID) {
							log.v ("Got DUID '\(duid)' as expected.  Keep it")
							pAddRawEntry(decryptedData, stripCRC: true)
							
							let timeStamp	= decryptedData.subdata(in: Range(position ... (position + 3))).leInt
							position		= position + 4
							
							//let secondRank	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							position		= position + 2
							
							let eventCode	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							position		= position + 2
							
							//let crcEvent	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							//position		= position + 2
							
							//var event					= [ String : String ]()
							//event["DUID Value"]			= "\(duid)"
							//event["Time Stamp Value"]	= "\(timeStamp)"
							//event["Second Rank Value"]	= "\(secondRank)"
							//event["Event Code"]			= "\(eventCode)"
							//event["CRC Event"]			= "\(crcEvent)"
							
							error?(timeStamp, eventCode)

							setExpectedDUID(duid + 1)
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
						log.v("Empty Event - all done")
						self.complete?(pRawData)
					}
				}
				else {
					log.e ("Bad CRC")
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
