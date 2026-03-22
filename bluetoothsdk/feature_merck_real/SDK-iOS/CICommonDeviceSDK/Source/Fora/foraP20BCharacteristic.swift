//
//  foraP20BCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/16/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraP20BCharacteristic: foraCommonCharacteristic {
	
	internal var mCount						: Int
	internal var mCurrentMeasurementEpoch	: TimeInterval
	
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
	// Function Name: didWriteValue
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
					case .clearMemory				:
						if (pPairing) { pWriteDeviceClockTime() }
						else {
							log.v ("\(command) after reading all measurements.  Go to sleep")
							pWriteCommand(.forceDeviceSleep)
						}
					case .writeDeviceClockTime		: pWriteCommand(.readDeviceModel)
					case .notificationEnterCommMode	:
						if (pPairing) {
							log.w ("\(command) during pairing. Clear Memory")
							pWriteCommand(.clearMemory)
						}
						else {
							log.e ("\(command) during measuring.  Read number of storage again")
							pWriteCommand(.readStorageNumberOfData)
						}
					case .readStorageNumberOfData	:
						if (pPairing) {
							log.w ("\(command) during pairing. Clear Memory")
							pWriteCommand(.clearMemory)
						}
						else {
							let count = pParseStorageNumberOfData(data.subdata(in: Range(2...5)))
							if (count == 0) {
								log.v ("\(command) - No data.  Finish")
								pWriteCommand(.forceDeviceSleep)
							}
							else {
								mCount = count
								log.v ("\(command) - count is \(count).  Read the oldest one's time")
								pReadStorageTime(mCount - 1)
							}
						}
					case .readStorageTime:
						if (pPairing) {
							log.w ("\(command) during pairing. Clear memory")
							pWriteCommand(.clearMemory)
						}
						else {
							mCurrentMeasurementEpoch = mParseResultTime(data.subdata(in: Range(2...5)))
							pReadStorageResult(mCount - 1)
						}
					case .readStorageResult			:
						if (pPairing) {
							log.w ("\(command) during pairing. Clear Memory")
							pWriteCommand(.clearMemory)
						}
						else {
							let (systolic, diastolic, meanArterial, heartRate)	= mParseResultData(data.subdata(in: Range(2...5)))
							
							var measurement	= [ String : String ]()
							measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", mCurrentMeasurementEpoch)
							measurement[CIKeys.systolic.rawValue]		= String(format: "%d", systolic)
							measurement[CIKeys.diastolic.rawValue]		= String(format: "%d", diastolic)
							measurement[CIKeys.mean_arterial.rawValue]	= String(format: "%d", meanArterial)
							measurement[CIKeys.heart_rate.rawValue]		= String(format: "%d", heartRate)
							measurement[CIKeys.type.rawValue]			= CIMeasurementType.bloodpressure.name
							
							log.v ("Got Measurement: \(measurement)")
							pMeasurements.append(measurement)
							
							mCount = mCount - 1
							
							if (mCount == 0) {
								log.v ("\(command).  No more measurements.  Clear history")
								pWriteCommand(.clearMemory)
							}
							else {
								log.v ("\(command).  \(mCount) remaining.  Read the next one's time")
								pReadStorageTime(mCount - 1)
							}
						}
					case .forceDeviceSleep:
						if (pPairing) {
							log.e ("\(command) while pairing - don't know what to do!")
						}
						else {
							log.v ("\(command) - indicate all data received")
							self.received?()
						}
					default: log.e ("\(command) - do not know what to do!")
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
	// Function Name: mParseResultTime
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseResultTime(_ data: Data) -> TimeInterval {
		let hour		= Int(data[3])
		let minute		= Int(data[2] & 0x3f)
		let month_high	= Int(data[1] & 0x01)
		let year		= (Int(data[1] & 0xfe) >> 1) + 2000
		let month_low	= Int(data[0] & 0xE0) >> 5
		let day			= Int(data[0] & 0x1f)
		let month		= (month_high << 3) + month_low
		let dateString	= String(format: "%04d-%02d-%02d %02d:%02d:00", year, month, day, hour, minute)
		
		let dateFormatterGet		= DateFormatter()
		dateFormatterGet.dateFormat	= "yyyy-MM-dd HH:mm:ss"
		
		if let date = dateFormatterGet.date(from: dateString) {
			return (date.timeIntervalSince1970)
		}
		else {
			log.e("Error in building the date")
			return (0)
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name: mParseResultData
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseResultData(_ data: Data) -> (Int, Int, Int, Int) {
		let systolic		= Int(data[0])
		let meanArterial	= Int(data[1])
		let diastolic		= Int(data[2])
		let heartRate		= Int(data[3])
		return (systolic, diastolic, meanArterial, heartRate)
	}

	//--------------------------------------------------------------------------------
	// Function Name: init
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCount						= 0
		mCurrentMeasurementEpoch	= 0.0

		super.init()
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
		pWriteCommand(.clearMemory)
	}
	
	override func measure()	{
		super.measure()
		pWriteCommand(.readStorageNumberOfData)
	}
	
}
