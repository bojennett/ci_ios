//
//  forTNGScaleCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraTNGScaleCharacteristic: foraCommonCharacteristic {
	
	internal enum state {
		case data1
		case data2
		case data3
		case data4
		case data5
	}
	
	internal var mState	: state = .data1
	internal var mData	= Data()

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
		log.v ("\(ciUtilities.hexStringFrom(data))")
		if let data = data {
			if ((data[0] == 0x01) && (data[1] == 0x00)) {
				log.e ("This is something strange that gets produced '\(ciUtilities.hexStringFrom(data))'.  just skip processing this")
				return
			}
			
			let checksumOK = ciUtilities.checkChecksum(data)
			
			if let startCheck = frame(rawValue: data[0]), let command = commands(rawValue: data[1]) {
				if (startCheck == .start) {
					switch (command) {
					case .readDeviceModel		:
						if (checksumOK) {
							pParseDeviceModel(data.subdata(in: Range(2...5)))
							pWriteCommand(.readDeviceSerialNumber1)
						}
						else {
							log.e ("Bad checksum on \(command).  Do not continue")
							pWriteCommand(.forceDeviceSleep)
						}
					case .readDeviceSerialNumber1	:
						if (checksumOK) {
							pParseSerialNumber1(data.subdata(in: Range(2...5)))
							pWriteCommand(.readDeviceSerialNumber2)
						}
						else {
							log.e ("Bad checksum on \(command).  Do not continue")
							pWriteCommand(.forceDeviceSleep)
						}
					case .readDeviceSerialNumber2	:
						if (checksumOK) {
							pParseSerialNumber2(data.subdata(in: Range(2...5)))
							mConfigured = true
						}
						else {
							log.e ("Bad checksum on \(command).  Do not continue")
							pWriteCommand(.forceDeviceSleep)
						}
					case .readScaleData				: mParseScaleData(data)
					default: log.e ("\(command) - do nothing")
					}
				}
			}
			else {
				if (mState != .data1) { mParseScaleData(data) }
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
		mReadScaleData(0)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: mReadScaleData()
	//--------------------------------------------------------------------------------
	//
	// Note - THIS IS A 7 BYTE COMMAND, not the typical 8 bytes command
	//
	//--------------------------------------------------------------------------------
	internal func mReadScaleData(_ index: Int) {
		log.v ("Index \(index)")
		let indexBytes	= ciUtilities.toLittleEndianData(index)
		
		var data		= Data()
		data.append (frame.start.rawValue)
		data.append (commands.readScaleData.rawValue)
		data.append (0x02)
		data.append (indexBytes[1])
		data.append (indexBytes[0])
		data.append (frame.stop.rawValue)
		data.append (ciUtilities.checksum(data))
		
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.writeValue(data, for: characteristic, type: .withResponse)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name: mParseRealTimeData
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseScaleData(_ data: Data) {
		log.v ("State \(mState)")
		
		switch (mState) {
		case .data1:
			mData.append(data)
			mState = .data2
		case .data2:
			mData.append(data)
			mState = .data3
		case .data3:
			mData.append(data)
			mState = .data4
		case .data4:
			mData.append(data)
			mState = .data5
		case .data5:
			mData.append(data)
			log.v ("Result: \(ciUtilities.hexStringFrom(mData))")
			
			if (ciUtilities.checkChecksum(mData) == false) {
				log.e ("Checksum error - cannot continue!!!!")
				pWriteCommand(.forceDeviceSleep)
			}
			else {
				if (mData.count >= 18) {	// Index of weight in kg*10
					let kgBytes		= mData.subdata(in: Range(16...17))
					log.v ("Weight in kg (bytes): \(ciUtilities.hexStringFrom(kgBytes))")
					let weightx10	= Int(ciUtilities.toBigEndianInt16(kgBytes))
					
					var measurement	= [ String : String ]()
					measurement[CIKeys.type.rawValue]			= CIMeasurementType.weight.name
					measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", Date().timeIntervalSince1970)
					measurement[CIKeys.weight_units.rawValue]	= CIWeightUnits.kg.name
					measurement[CIKeys.weight_value.rawValue]	= String(format: "%0.1f", Double(weightx10) / 10.0)
					pMeasurements.append(measurement)
					received?()
					
					pWriteCommand(.forceDeviceSleep)
				}
			}
		}
	}

}
