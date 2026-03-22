//
//  bcsdTraceEventCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdTraceEventCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E372") }
			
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
				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					if (pRunning == false) {
						log.w ("Received an event, but wasn't asking for one - skip")
						return
					}

					var position				= 0
					let (_, eventPresent, _, lastEvent, characteristicLocked) = pDecodeFlags(decryptedData[position])
					position					= position + 1
					
					if (characteristicLocked) {
						pAddRawEntry(decryptedData, stripCRC: true)
						
						log.e ("Hmmm... Characteristic Locked")
						self.complete?(-1)
					}
					else {
						if (eventPresent) {		// Has C1 Data
							pAddRawEntry(decryptedData, stripCRC: true)

							let (rid, rtc_id) = pDecodeRID_RTCID(decryptedData, position: position)		// Get the RID and RTC_ID
							position		= position + 6

							let duid 		= decryptedData.subdata(in: Range(position ... (position + 3))).leInt
							position		= position + 4
							
							let timeStamp	= decryptedData.subdata(in: Range(position ... (position + 3))).leInt
							position		= position + 4
							
							let secondRank	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							position		= position + 2
							
							let eventCode	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							position		= position + 2

							let crcEvent	= decryptedData.subdata(in: Range(position ... (position + 1))).leUInt16
							position		= position + 2

							var event					= [ String : String ]()
							event["DUID Value"]			= "\(duid)"
							event["RID"]				= "\(rid)"
							event["RTC_ID"]				= "\(rtc_id)"
							event["Time Stamp Value"]	= "\(timeStamp)"
							event["Second Rank Value"]	= "\(secondRank)"
							event["Event Code"]			= "\(eventCode)"
							event["CRC Event"]			= "\(crcEvent)"
							
							pMeasurements.append(event)
							log.v ("Event: \(event)")
							
							//self.received?()	// Needed for 'getOne' command
							if (lastEvent) {
								log.i ("Last event: DUID = \(duid)")
								self.complete?(duid + 1)
							}
						}
						else {
							log.v("Empty Event - all done")
							self.complete?(-1)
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
			self.mConfigured = true
		}
	}
}
