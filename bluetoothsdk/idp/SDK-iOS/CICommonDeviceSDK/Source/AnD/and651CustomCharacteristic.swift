//
//  andBPCustomCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class and651CustomCharacteristic: ci_obc_template {
	
	internal enum commandType: UInt8 {
		case read				= 0x00
		case write				= 0x01
	}
	
	internal enum commandCode: UInt8 {
		case setTime			= 0x01
		case disconnect			= 0x03
		case unpair				= 0x10
		case deleteAllMemory	= 0x12
		case setBufferSize		= 0xa6
		case readBufferSize		= 0xd6
		case enableAllData		= 0xe1
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("Do nothing")
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func writeTimeCommand() {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				let date	= Date()
				
				let calendar	= Calendar.current
				let year		= UInt8(calendar.component(.year, from: date) - 2000)
				let month		= UInt8(calendar.component(.month, from: date))
				let day			= UInt8(calendar.component(.day, from: date))
				let hour		= UInt8(calendar.component(.hour, from: date))
				let minute		= UInt8(calendar.component(.minute, from: date))
				let second		= UInt8(calendar.component(.second, from: date))
				
				log.v ("\(year)-\(month)-\(day) -- \(hour):\(minute):\(second)")

				var data			= Data()
				data.append(0x08)
				data.append(commandType.write.rawValue)
				data.append(commandCode.setTime.rawValue)
				data.append(year)
				data.append(month)
				data.append(day)
				data.append(hour)
				data.append(minute)
				data.append(second)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("Not connected - can't send")
			}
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
	func readBufferSize() {
		log.v ("")
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(0x02)
				data.append(commandType.read.rawValue)
				data.append(commandCode.readBufferSize.rawValue)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("_readBufferSize: Not connected - can't send command")
			}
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
	func setBufferSize(_ entries: Int) {
		log.v ("\(entries) entries")
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(0x03)
				data.append(commandType.write.rawValue)
				data.append(commandCode.setBufferSize.rawValue)
				data.append(UInt8(entries))
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("_setBufferSize: Not connected - can't send command")
			}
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
	func writeDisconnect() {
		log.v ("")
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(0x02)
				data.append(commandType.write.rawValue)
				data.append(commandCode.disconnect.rawValue)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("_writeDisconnect: Not connected - can't send command")
			}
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
	func writeEnableAllData() {
		log.v ("")
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(0x02)
				data.append(commandType.write.rawValue)
				data.append(commandCode.enableAllData.rawValue)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("_writeEnableAllData: Not connected - can't send command")
			}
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
	override func didWriteValue() {
		log.v ("Do nothing")
	}

}
