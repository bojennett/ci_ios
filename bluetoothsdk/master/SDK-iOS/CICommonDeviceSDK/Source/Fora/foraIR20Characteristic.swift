//
//  foraIR20Characteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraIR20Characteristic: foraCommonCharacteristic {
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Notifying: \(isNotifying)")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v ("")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			if (ciUtilities.checkChecksum(data) == false) {
				log.e ("Bad checksum")
				return
			}
			
			if let startCheck = frame(rawValue: data[0]), let command = commands(rawValue: data[1]) {
				if (startCheck == .start) {
					switch (command) {
					case .readDeviceModel			:
						pParseDeviceModel(data.subdata(in: Range(2...5)))
						pWriteCommand(.readDeviceSerialNumber1)
					case .readDeviceSerialNumber1	:
						pParseSerialNumber1(data.subdata(in: Range(2...5)))
						pWriteCommand(.readDeviceSerialNumber2)
					case .readDeviceSerialNumber2	:
						pParseSerialNumber2(data.subdata(in: Range(2...5)))
						mConfigured = true
					case .startIRTempMeasurement	: mParseIRTempMeasurement(data.subdata(in: Range(2...5)))
					default: log.e ("\(command) - do nothing")
					}
				}
			}
		}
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
	// Function Name: pair/measure
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair()	{
		super.pair()
		pWriteCommand(.readDeviceModel)
	}
	
	override func measure()	{
		super.measure()
		pWriteCommand(.startIRTempMeasurement)
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name: mParseRealTimeData
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseIRTempMeasurement(_ data: Data) {
		log.v ("\(ciUtilities.hexStringFrom(data))")
		
		let objectTempBytes	= data.subdata(in: Range(0...1))
		let objectTempx10	= ciUtilities.toLittleEndianInt16(objectTempBytes)
		
		var measurement	= [ String : String ]()
		measurement[CIKeys.type.rawValue]			= CIMeasurementType.thermometer.name
		measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", Date().timeIntervalSince1970)
		measurement[CIKeys.temp_units.rawValue]		= CITemperatureUnits.celsius.name
		measurement[CIKeys.temperature.rawValue]	= String(format: "%0.1f", Double(objectTempx10) / 10.0)
		pMeasurements.append(measurement)
		received?()
		
		pWriteCommand(.forceDeviceSleep)
	}

}
