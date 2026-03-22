//
//  bcsd_char_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/10/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsd_char_template: ci_obc_template {
	
	internal enum commands: UInt8 {
		case getOne		= 0x00
		case getFrom	= 0x01
		case deleteAll	= 0x02
	}
	
	var received: (()->())?
	var complete: ((_ duid: Int)->())?
	var failed: (()->())?

	internal var pRawData			: [ bcsdRawDatum ]
	internal var pRunning			: Bool

	override init() {
		pRawData		= [ bcsdRawDatum ]()
		pRunning		= false
		
		super.init()
	}

	var rawData: [ bcsdRawDatum ] { return pRawData }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pAddRawEntry(_ data: Data, stripCRC: Bool) {
		var rawEntry = bcsdRawDatum()
		rawEntry.timestamp_GL	= Int(Date().timeIntervalSince1970)
		if (stripCRC) {
			rawEntry.raw_data	= "\(data.subdata(in: Range(0...data.count - 3)).hexValue.lowercased())"
		}
		else {
			rawEntry.raw_data	= "\(data.hexValue.lowercased())"
		}
		pRawData.append(rawEntry)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: getOne
	//--------------------------------------------------------------------------------
	//
	// Get one event
	//
	//--------------------------------------------------------------------------------
	func getOne(_ duid: Int) {
		var data = Data()
		
		// Append UInt32 timestamp to data bytes.
		data.append(commands.getOne.rawValue)	// "Get one event from DUID parameter"
		
		let duidBytes = ciUtilities.toLittleEndianData(duid)
		data.append(contentsOf: duidBytes)

		// Append CRC.
		let crc = bcsdUtilities.getCRC(data)
		let crcData	= ciUtilities.toLittleEndianData(crc)
		data.append(contentsOf: crcData)
		log?.v ("Command:   \(data.hexString)")

		// Encrypt timestamp.
		let encryptedData = bcsdUtilities.encrypt(data)
		
		if let encryptedData = encryptedData {
			if let peripheral = pPeripheral, let characteristic = pCharacteristic {
				DispatchQueue.main.async {
					peripheral.writeValue(encryptedData, for: characteristic, type: .withoutResponse)
				}
			}
			else {
				log.v ("Peripheral or characteristic is null.  Cannot continue")
				self.failed?()
			}
		}
		else {
			log.e ("Encryption not successful")
			self.failed?()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name: getFrom
	//--------------------------------------------------------------------------------
	//
	// Get one event
	//
	//--------------------------------------------------------------------------------
	func getFrom(_ duid: Int) {
		var data = Data()
		
		// Append UInt32 timestamp to data bytes.
		data.append(commands.getFrom.rawValue)	// "Get all events from DUID parameter"
		
		let duidBytes = ciUtilities.toLittleEndianData(duid)
		data.append(contentsOf: duidBytes)

		// Append CRC.
		let crc = bcsdUtilities.getCRC(data)
		let crcData	= ciUtilities.toLittleEndianData(crc)
		data.append(contentsOf: crcData)
		log?.v ("Command:   \(data.hexString)")

		// Encrypt timestamp.
		let encryptedData = bcsdUtilities.encrypt(data)
		
		if let encryptedData = encryptedData {
			if let peripheral = pPeripheral, let characteristic = pCharacteristic {
				DispatchQueue.main.async {
					peripheral.writeValue(encryptedData, for: characteristic, type: .withoutResponse)
				}
			}
			else {
				log.v ("Peripheral or characteristic is null.  Cannot continue")
				self.failed?()
			}
		}
		else {
			log.e ("Encryption not successful")
			self.failed?()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func setRunning() {
		pRunning = true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: pDecodeFlags
	//--------------------------------------------------------------------------------
	//
	// Decodes the flags field of event characteristics
	//
	//--------------------------------------------------------------------------------
	internal func pDecodeFlags(_ flags: UInt8) -> (Bool, Bool, Bool, Bool, Bool) {
		let badRequest				= ((flags & 0x01) != 0)
		let eventPresent			= ((flags & 0x02) != 0)
		let firstEvent				= ((flags & 0x04) != 0)
		let lastEvent				= ((flags & 0x08) != 0)
		let characteristicLocked	= ((flags & 0x10) != 0)
		
		return (badRequest, eventPresent, firstEvent, lastEvent, characteristicLocked)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: pDecodeRID_RTCID
	//--------------------------------------------------------------------------------
	//
	// Get the RID and RTC_ID
	//
	//--------------------------------------------------------------------------------
	internal func pDecodeRID_RTCID(_ data: Data, position: Int) -> (Int, Int) {
		let rid		= data.subdata(in: Range((position + 0) ... (position + 3))).leInt
		let rtc_id	= Int(data.subdata(in: Range((position + 4) ... (position + 5))).leUInt16)
		
		return (rid, rtc_id)
	}
}

