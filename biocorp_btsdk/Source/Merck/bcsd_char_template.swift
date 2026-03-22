//
//  bcsd_char_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/10/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsd_char_template {
	internal var pPeripheral		: CBPeripheral?
	internal var pCharacteristic	: CBCharacteristic?
	
	internal var pPairing			= false
	
	internal var pConfigured		: Bool
	internal var pDiscovered		: Bool
	
	var key							: Data
	var seed						: Data
	
	class var uuid		: CBUUID {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return CBUUID()
	}
	
	class func hit(_ characteristic: CBCharacteristic) -> Bool {
		return (characteristic.uuid == uuid)
	}

	internal enum commands: UInt8 {
		case getOne		= 0x00
		case getFrom	= 0x01
		case deleteAll	= 0x02
	}
	
	var received: ((_ advance: Bool)->())?
	var complete: ((_ raw_data: [ bcsdRawDatum ])->())?
	var failed: (()->())?

	internal var pRawData			: [ bcsdRawDatum ]
	internal var pExpectedDUID		: Int

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		pRawData		= [ bcsdRawDatum ]()
		pConfigured		= false
		pDiscovered		= false
		pExpectedDUID	= -1
		key				= Data()
		seed			= Data()
	}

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
	func getOne(_ fromWho: String, _ duid: Int) {
		var data = Data()
		
		// Append UInt32 timestamp to data bytes.
		data.append(commands.getOne.rawValue)	// "Get one event from DUID parameter"
		
		let duidBytes = duid.leData32
		data.append(contentsOf: duidBytes)

		// Append CRC.
		let crc = bcsdUtilities.getCRC(data)
		let crcData	= crc.leData16
		data.append(contentsOf: crcData)
		log?.v ("Command: \(data.hexString) - '\(fromWho)' DUID #\(duid)")

		// Encrypt timestamp.
		let encryptedData = bcsdUtilities.encrypt(data, key: key, seed: seed)
		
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
	func getFrom(_ fromWho: String, _ duid: Int) {
		var data = Data()
		
		// Append UInt32 timestamp to data bytes.
		data.append(commands.getFrom.rawValue)	// "Get all events from DUID parameter"
		
		let duidBytes = duid.leData32
		data.append(contentsOf: duidBytes)

		// Append CRC.
		let crc = bcsdUtilities.getCRC(data)
		let crcData	= crc.leData16
		data.append(contentsOf: crcData)
		log?.v ("Command:   \(data.hexString) - '\(fromWho)' DUID #\(duid)")

		// Encrypt timestamp.
		let encryptedData = bcsdUtilities.encrypt(data, key: key, seed: seed)
		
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
	internal func setExpectedDUID(_ newDUID: Int) {
		pExpectedDUID = newDUID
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
	// Get the RID, RTC_ID, and DUID.  These exist if the "eventPresent" flag is
	// true in the flags field. It means we have "C1" data
	//
	//--------------------------------------------------------------------------------
	internal func pDecodeHeader(_ data: Data, position: Int) -> (Int, Int, Int) {
		let rid		= data.subdata(in: Range((position + 0) ... (position + 3))).leInt
		let rtc_id	= Int(data.subdata(in: Range((position + 4) ... (position + 5))).leUInt16)
		let duid 	= data.subdata(in: Range((position + 6) ... (position + 9))).leInt

		return (rid, rtc_id, duid)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didConnect(_ pairing: Bool) {
		pPairing		= pairing
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		pPeripheral		= peripheral
		pCharacteristic	= characteristic
		pDiscovered		= true
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateNotificationState(_ isNotifying: Bool) {
		if let characteristic = pCharacteristic {
			log.v ("\(characteristic.prettyID) -> \(isNotifying)")
		}
		else {
			log.e ("No characteristic to update: \(isNotifying)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func read() {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.readValue(for: characteristic)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func write(_ data: Data) {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func writeWithoutResponse(_ data: Data) {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withoutResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var configured: Bool { return pConfigured }
	var discovered: Bool { return pDiscovered }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func enableNotifications() {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.setNotifyValue(true, for: characteristic)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDisconnect() {
		pConfigured	= false
		pDiscovered	= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didWriteValue() {
		if let characteristic = pCharacteristic {
			log.e("\(characteristic.prettyID): Don't know what to do.  Should override maybe?")
		}
		else {
			log.e("Missing characteristic: Don't know what to do.  Should override maybe?")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateValue(_ value: Data?) {
		if let characteristic = pCharacteristic {
			log.e("\(characteristic.prettyID): Don't know what to do.  Should override maybe?")
		}
		else {
			log.e("Missing characteristic: Don't know what to do.  Should override maybe?")
		}
	}

}

