//
//  j1790TxCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class j1790TxCharacteristic: ci_obc_template {

	override class var uuid: CBUUID { return CBUUID(string: "FFF6".uppercased()) }
	
	internal enum commands: UInt8 {
		case setTime							= 0x01
		case getTime							= 0x41
		case setPersonalInformation				= 0x02
		case getPersonalInformation				= 0x42
		case setDeviceBasicParameters			= 0x03
		case getDeviceBasicParameters			= 0x04
		case setDeviceIDCode					= 0x05
		case realTimeStepMode					= 0x09
		case setTargetSteps						= 0x0b
		case getTargetSteps						= 0x4b
		case readDeviceBattery					= 0x13
		case readMACAddress						= 0x22
		case readSoftwareVersionNumber			= 0x27
		case factoryReset						= 0x12
		case mcuReset							= 0x2e
		case setBluetoothName					= 0x3d
		case readBluetoothName					= 0x3e
		case setAutoHeartRateMonitoringPeriod	= 0x2a
		case readAutoHeartRateMonitoringPeriod	= 0x2b
		case setAlarm							= 0x23
		case notification						= 0x4d
		case setActivityPeriod					= 0x25
		case readActivityPeriod					= 0x26
		case getTotalStepsData					= 0x51
		case getDetailedStepsData				= 0x52
		case getDetailedSleepData				= 0x53
		case getHeartRateData					= 0x54
		case getSingleHRData					= 0x55
		case getPPG_ECGHistory					= 0x56
		case getAlarmData						= 0x57
		case getExerciseData					= 0x5c
		case exerciseModeControl				= 0x19
		case updatePaceDistanceHeartbeat		= 0x17
		case deviceHeartRateData				= 0x18
		case sendMotorVibrationSignal			= 0x36
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v ("")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWrite(_ value: Data) {
		var data = value
		for _ in data.count..<15 { data.append(0x00) }
		data.append(ciUtilities.checksum(data))

		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else {
			log.e ("Either peripheral or characteristic does not exist")
		}

	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setTime() {
		var data	= Data()
		data.append(commands.setTime.rawValue)
		
		let date		= Date()
		let calendar	= Calendar.current
		let components	= calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
		
		let fullYear	= components.year ?? 2000
		let year2K		= fullYear - 2000
		let year		= ciUtilities.uint8tobcd(UInt8(year2K & 0xff))
		
		let month		= ciUtilities.uint8tobcd(UInt8((components.month ?? 1) & 0xff))
		let day			= ciUtilities.uint8tobcd(UInt8((components.day ?? 1)) & 0xff)
		let hour		= ciUtilities.uint8tobcd(UInt8((components.hour ?? 0) & 0xff))
		let minute		= ciUtilities.uint8tobcd(UInt8((components.minute ?? 0) & 0xff))
		let second		= ciUtilities.uint8tobcd(UInt8((components.second ?? 0) & 0xff))

		data.append(year)
		data.append(month)
		data.append(day)
		data.append(hour)
		data.append(minute)
		data.append(second)
		
		mWrite(data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func readBattery() {
		var data	= Data()
		data.append(commands.readDeviceBattery.rawValue)
		data.append(0x99)
		mWrite(data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func readMacAddress() {
		var data	= Data()
		data.append(commands.readMACAddress.rawValue)
		mWrite(data)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func readSoftwareVersionNumber() {
		var data	= Data()
		data.append(commands.readSoftwareVersionNumber.rawValue)
		mWrite(data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func sendMotorVibration() {
		var data	= Data()
		data.append(commands.sendMotorVibrationSignal.rawValue)
		data.append(0x01)
		mWrite(data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getTotalSteps() {
		var data	= Data()
		data.append(commands.getTotalStepsData.rawValue)
		data.append(0x00)
		mWrite(data)
	}

}
