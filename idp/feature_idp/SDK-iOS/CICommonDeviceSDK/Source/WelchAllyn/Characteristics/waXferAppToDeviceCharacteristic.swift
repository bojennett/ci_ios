//
//  waAppXferToDeviceCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/24/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class waXferAppToDeviceCharacteristic: waCommonCharacteristic {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteCommand(_ command: commandCode) {
		log.v ("\(command)")
		if (pPeripheral?.state == .connected) {
			var data			= Data()
			data.append(command.rawValue)
			if let characteristic = pCharacteristic {
				pPeripheral?.writeValue(data, for: characteristic, type: .withResponse)
			}
			else { log.e ("characteristic is nil") }
		}
		else {
			log.e ("Not connected - can't send command \(command)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteCommand(_ command: commandCode, withValue value: UInt32) {
		log.v ("\(command): \(value)")
		if (pPeripheral?.state == .connected) {
			var writeCommand	= command.rawValue
			var code			= value
			let data			= NSMutableData(bytes:&writeCommand, length: MemoryLayout<UInt8>.size)
			data.append(&code, length: MemoryLayout<UInt32>.size)
			if let characteristic = pCharacteristic {
				pPeripheral?.writeValue(data as Data, for: characteristic, type: .withResponse)
			}
			else { log.e ("characteristic is nil") }
		}
		else {
			log.e ("Not connected - can't send command \(command)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteCommand(_ command: commandCode, withData data: Data) {
		log.v ("\(command): \(ciUtilities.hexStringFrom(data))")
		if (pPeripheral?.state == .connected) {
			var writeCommand	= command.rawValue
			let writeData		= NSMutableData(bytes:&writeCommand, length: MemoryLayout<UInt8>.size)
			writeData.append(data)
			if let characteristic = pCharacteristic {
				pPeripheral?.writeValue(data as Data, for: characteristic, type: .withResponse)
			}
			else { log.e ("characteristic is nil") }
		}
		else {
			log.e ("Not connected - can't send command \(command)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteEnableCommand() {
		var data	= Data()
		data.append(0x00)
		data.append(0x00)
		data.append(0x00)
		data.append(0x00)
		data.append(0x00)
		data.append(0x00)
		data.append(0x00)
		mWriteCommand(commandCode.enable, withData: data)
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v ("Do nothing")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		self.mWriteEnableCommand()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func sendTimeOffset()		{ self.mWriteCommand(.timeOffset, withValue: pTimeOffset()) }
	func sendAckDisconnect()	{ self.mWriteCommand(.ack_disconnect)	}
	func sendVerificationCode(_ value: UInt32) { self.mWriteCommand(.verificationCode, withValue: value) }
	func sendAccountID(_ value: UInt32) { self.mWriteCommand(.accountID, withValue: value) }
}
