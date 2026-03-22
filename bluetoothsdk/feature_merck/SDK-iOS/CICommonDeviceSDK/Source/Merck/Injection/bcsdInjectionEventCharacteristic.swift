//
//  bcsdInjectionEventCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdInjectionEventCharacteristic: bcsd_char_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E362") }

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
				log.v ("Decrypted data: \(decryptedData.hexString)")
				
				let crc = bcsdUtilities.getCRC(decryptedData)
				if (crc == 0) {
					if (pRunning == false) {
						log.w ("Received an event, but wasn't asking for one - skip")
						return
					}

					var position = 0
					
					// Read flags
					let (badRequest, eventPresent, _, lastEvent, characteristicLocked) = pDecodeFlags(decryptedData[position])
					position = position + 1
					
					// Characteristic Is Locked
					if (characteristicLocked) {
						pAddRawEntry(decryptedData, stripCRC: true)
						
						log.e ("Hmmm... Characteristic Locked")
						self.complete?(-1)
					}
					else {
						// Read injection event if present.
						if (eventPresent == true) {
							pAddRawEntry(decryptedData, stripCRC: true)
							
							// Extended injection flags
							var hasPressTimeAfterEndOfInjection	: Bool = false
							var hasTemperature					: Bool = false
							var incrementsDelivered				: Int = 0			// C2 data
							var incrementSet					: Int = 0			// C3 data
							var mountingID						: Int = 0
							var orientation						: Int = 0
							var pressTimeAfterEndOfInjection	: Int = 0			// C7 data (press time after end of injection)
							var temperature						: Int = 0			// C8 data (temperature)

							let (rid, rtc_id) = pDecodeRID_RTCID(decryptedData, position: position)		// Get the RID and RTC_ID
							position		= position + 6

							let duid 		= decryptedData.subdata(in: Range((position + 0) ... (position + 3))).leInt
							position		= position + 4

							// Read injection event flags.
							let injectionFlags					= decryptedData[position]
							let injectionComplete				= ((injectionFlags & 0x01) != 0)
							let incrementDeliveredPresent		= ((injectionFlags & 0x02) != 0)
							let incrementSetPresent				= ((injectionFlags & 0x04) != 0)
							let orientationPresent				= ((injectionFlags & 0x08) != 0)
							let hasMountingID					= ((injectionFlags & 0x10) != 0)
							let algoParamsAboveConfidenceLevel	= ((injectionFlags & 0x20) != 0)
							let isPriming						= ((injectionFlags & 0x40) != 0)
							let hasExtendedInjectionFlags		= ((injectionFlags & 0x80) != 0)
							position			= position + 1
							
							if (hasExtendedInjectionFlags == true) {
								// Read extended injection event flags.
								let extendedInjectionFlags		= decryptedData[position]
								hasPressTimeAfterEndOfInjection = ((extendedInjectionFlags & 0x01) != 0)
								hasTemperature					= ((extendedInjectionFlags & 0x02) != 0)
								position		= position + 1
							}

							let timestampValue	= decryptedData.subdata(in: Range((position + 0) ... (position + 3))).leInt + Int(Date().timeIntervalSince1970) - bcsdUtilities.offset
							position			= position + 4

							// Read second rank.
							let secondRankValue	= decryptedData.subdata(in: Range((position + 0) ... (position + 1))).leUInt16
							position			= position + 2
							
							// Read increments delivered value if present.
							if (incrementDeliveredPresent == true) {
								incrementsDelivered = Int(decryptedData[position])
								position = position + 1
							}
							
							// Read increments set value if present.
							if (incrementSetPresent == true) {
								incrementSet = Int(decryptedData[position])
								position = position + 1
							}
							
							// Read orientation value if present. (C4 data)
							if (orientationPresent == true) {
								orientation = Int(Int8(bitPattern: UInt8(decryptedData[position])))
								position = position + 1
							}
							
							// Read mounting ID value if present. (C5 data)
							if (hasMountingID == true) {
								mountingID		= decryptedData.subdata(in: Range((position) ... (position + 1))).leUInt16
								position = position + 2
							}
							
							// Read press time value (C7 data)
							if (hasPressTimeAfterEndOfInjection == true) {
								pressTimeAfterEndOfInjection = Int(decryptedData[position])
								position = position + 1
							}
							
							// Read temperature (C8 data)
							if (hasTemperature == true) {
								temperature	= Int(decryptedData[position])
								position = position + 1
							}
							
							var measurement	= [ String : String ]()
							measurement[CIKeys.type.rawValue]						= CIMeasurementType.injection.name
							measurement[CIKeys.epoch.rawValue]						= "\(timestampValue)"
							measurement["DUID"]										= "\(duid)"
							measurement["RID"]										= "\(rid)"
							measurement["RTC_ID"]									= "\(rtc_id)"
							measurement["Injection Complete"]						= "\(injectionComplete)"
							measurement["Algorithm Params Above Confidence Level"]	= "\(algoParamsAboveConfidenceLevel)"
							measurement["Bad Request"]								= "\(badRequest)"
							measurement["Priming Injection"]						= "\(isPriming)"
							measurement["Increment Set Present"]					= "\(incrementSetPresent)"
							measurement["Increment Set"]							= "\(incrementSet)"
							measurement["Second Rank Value"]						= "\(secondRankValue)"
							measurement["Increment Delivered Present"]				= "\(incrementDeliveredPresent)"
							measurement["Increments Delivered"]						= "\(incrementsDelivered)"
							measurement["Has Mounting ID"]							= "\(hasMountingID)"
							measurement["Mounting ID"]								= "\(mountingID)"
							measurement["Orientation Present"]						= "\(orientationPresent)"
							measurement["Orientation"]								= "\(orientation)"
							measurement["Has Press Time After End of Injection"]	= "\(hasPressTimeAfterEndOfInjection)"
							measurement["Press Time After End of Injection"]		= "\(pressTimeAfterEndOfInjection)"
							measurement["Has Temperature"]							= "\(hasTemperature)"
							measurement["Temperature"]								= "\(temperature)"
								
							pMeasurements.append(measurement)
							log.v ("Injection: \(measurement)")

							//self.received?()
							if (lastEvent) {
								log.i ("Last event: DUID = \(duid)")
								self.complete?(duid + 1)
							}
						}
						else {
							log.v("Empty Injection - all done")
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
