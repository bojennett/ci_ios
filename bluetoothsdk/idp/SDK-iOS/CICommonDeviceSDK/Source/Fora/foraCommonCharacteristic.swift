//
//  foraCommonCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/16/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraCommonCharacteristic: ci_obc_template {
	var received: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	// UUID
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID {
		return CBUUID(string: "00001524-1212-efde-1523-785feabcd123")
	}

	//--------------------------------------------------------------------------------
	//
	// Framing
	//
	//--------------------------------------------------------------------------------
	internal enum frame: UInt8 {
		case start		= 0x51
		case stop		= 0xA3
	}
	
	//--------------------------------------------------------------------------------
	//
	// Commands
	//
	//--------------------------------------------------------------------------------
	internal enum commands: UInt8 {
		case readDeviceClockTime		= 0x23
		case readDeviceModel			= 0x24
		case readStorageTime			= 0x25
		case readStorageResult			= 0x26
		case readDeviceSerialNumber1	= 0x27
		case readDeviceSerialNumber2	= 0x28
		case readStorageNumberOfData	= 0x2b
		case writeDeviceClockTime		= 0x33
		case startIRTempMeasurement		= 0x41
		case readRealTimeData			= 0x49
		case forceDeviceSleep			= 0x50
		case clearMemory				= 0x52
		case notificationEnterCommMode	= 0x54
		case readScaleData				= 0x71
	}
	
	internal var pPairing				: Bool
	
	//--------------------------------------------------------------------------------
	// Function Name: initializer
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init()		{
		pPairing	= false
		super.init()
	}
		
	//--------------------------------------------------------------------------------
	// Function Name: pair
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pair()		{
		pPairing	= true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: measure
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure()	{
		pPairing	= false
	}

	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: pWriteCommand
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pWriteCommand(_ command: commands) {
		log.v ("\(command)")
		
		var data	= Data()
		data.append (frame.start.rawValue)
		data.append (command.rawValue)
		data.append (0x00)
		data.append (0x00)
		data.append (0x00)
		data.append (0x00)
		data.append (frame.stop.rawValue)
		data.append (ciUtilities.checksum(data))
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name: pParseDeviceModel
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pParseDeviceModel(_ data: Data) {
		pAttributes["Model"]	= String(format: "%02X%02X", data[1], data[0])
	}

	//--------------------------------------------------------------------------------
	// Function Name: pParseSerialNumber1
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pParseSerialNumber1(_ data: Data) {
		pAttributes["Serial Number"]	= String(format: "%02X%02X%02X%02X", data[3], data[2], data[1], data[0])
	}

	//--------------------------------------------------------------------------------
	// Function Name: pParseSerialNumber2
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pParseSerialNumber2(_ data: Data) {
		let sn2 = String(format: "%02X%02X%02X%02X", data[3], data[2], data[1], data[0])
		if let existingAttributes = pAttributes["Serial Number"] {
			pAttributes["Serial Number"]	= "\(existingAttributes) \(sn2)"
		}
		else {
			pAttributes["Serial Number"]	= sn2
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name: pParseStorageNumberOfData
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pParseStorageNumberOfData(_ data: Data) -> Int {
		let value = Int(ciUtilities.toLittleEndianInt16(data.subdata(in: Range(0...1))))
		return (value)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: readStorageTime()
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pReadStorageTime(_ index: Int) {
		log.v ("Index \(index)")
		let indexBytes	= ciUtilities.toLittleEndianData(index)
		
		var data		= Data()
		data.append (frame.start.rawValue)
		data.append (commands.readStorageTime.rawValue)
		data.append (indexBytes[1])
		data.append (indexBytes[0])
		data.append (0x00)
		data.append (0x00)
		data.append (frame.stop.rawValue)
		data.append (ciUtilities.checksum(data))
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name: readStorageResult()
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pReadStorageResult(_ index: Int) {
		log.v ("Index \(index)")
		let indexBytes	= ciUtilities.toLittleEndianData(index)
		
		var data		= Data()
		data.append (frame.start.rawValue)
		data.append (commands.readStorageResult.rawValue)
		data.append (indexBytes[0])
		data.append (indexBytes[1])
		data.append (0x00)
		data.append (0x00)
		data.append (frame.stop.rawValue)
		data.append (ciUtilities.checksum(data))
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name: writeDeviceClockTime
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func pWriteDeviceClockTime() {
		log.v ("")
		let now			= Date()
		let calendar	= Calendar.current
		let year		= calendar.component(.year, from: now) - 2000
		let month		= calendar.component(.month, from: now)
		let day			= calendar.component(.day, from: now)
		let hour		= calendar.component(.hour, from: now)
		let minute		= calendar.component(.minute, from: now)
		
		let month_low	= month & 0x07
		let month_high	= ((month & 0x08) >> 3)
		
		var value		= hour & 0x1f						// Lower 5 bits of minute in 'byte 0'
		value			= value | ((minute & 0x3f) <<  8)	// Lower 6 bits of hour in 'byte 1'
		value			= value | ((month_high) << 16)		// Upper 1 bit of month in bit 0 of 'byte 2'
		value			= value | ((year   & 0x7f) << 17)	// Lower 7 bits of year in upper bits of 'byte 2'
		value			= value | ((day    & 0x1f) << 24)	// Lower 5 bits of day in 'byte 3'
		value			= value | ((month_low) << 29)		// Lower 3 bits of month in upper bits of 'byte 3'
		let nowBytes	= ciUtilities.toBigEndianData(value)
		
		var data		= Data()
		data.append (frame.start.rawValue)
		data.append (commands.writeDeviceClockTime.rawValue)
		data.append (nowBytes[0])
		data.append (nowBytes[1])
		data.append (nowBytes[2])
		data.append (nowBytes[3])
		data.append (frame.stop.rawValue)
		data.append (ciUtilities.checksum(data))
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

}
