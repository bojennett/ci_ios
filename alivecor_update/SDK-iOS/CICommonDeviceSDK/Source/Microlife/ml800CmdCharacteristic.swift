//
//  ml800CmdCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class ml800CmdCharacteristic: ci_obc_template {
		
	internal enum commandType: UInt8 {
		case readAllHistory				= 0x00	// Also sets date and time
		case clearAllHistory			= 0x03
		case disconnect					= 0x04
		case readUserIDandVersion		= 0x05
		case writeNewUserID				= 0x06
	}
	
	internal enum codeType: UInt8 {
		case response					= 0x31
		case header						= 0x4d
		case ack						= 0x81
		case nack						= 0x91
	}
	
	internal var mOutstandingCommand	= commandType.readAllHistory
	internal var mMeasurementData		= Data()
	internal var mMeasurementLength		= 0

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// The first 28 bytes are basically useless.  The first 7 bytes will have
	// information about the number of samples there are and the user ID, but we don't
	// really care.  The next 21 bytes are reserved.  Then the real fun starts
	//
	//--------------------------------------------------------------------------------
	internal func mParseMeasurements(_ data: Data) {
		if (data.count == 28) { return }	// Nothing there
		let realMeasurements = data.subdata(in: Range(28...(data.count - 1)))
		
		var index = 0
		while (index < realMeasurements.count) {
			let thisSample = realMeasurements.subdata(in: Range(index...(index + 6)))
			
			let systolic	= Int(thisSample[0])
			let diastolic	= Int(thisSample[1])
			let pulse_rate	= Int(thisSample[2])
			
			let day			= Int(thisSample[3]) & 0x3f
			let hour		= Int(thisSample[4]) & 0x3f
			let minute		= Int(thisSample[5])
			
			let year		= 2000 + Int(thisSample[6])
			
			let monthLow	= Int(thisSample[3] & 0xc0) >> 6
			let monthHigh	= Int(thisSample[4] & 0xc0) >> 4
			let month		= monthHigh + monthLow
			
			let calendar	= Calendar(identifier: .gregorian)
			let components	= DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: 0)
			
			let date		= calendar.date(from: components)!
			
			log.v ("\(ciUtilities.hexStringFrom(thisSample)): \(systolic)/\(diastolic) @ \(pulse_rate): \(month)/\(day)/\(year) - \(hour):\(minute):00 [\(String(format:"%02X",monthHigh)):\(String(format:"%02X", monthLow))] => \(Int(date.timeIntervalSince1970))")
			
			let epoch = date.timeIntervalSince1970
			
			var measurement = [ String : String ]()
			measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", epoch)
			measurement[CIKeys.heart_rate.rawValue]		= String(format: "%d", pulse_rate)
			measurement[CIKeys.bp_units.rawValue]		= CIUoM.MillimetresOfMercury.name
			measurement[CIKeys.systolic.rawValue]		= String(format: "%d", systolic)
			measurement[CIKeys.diastolic.rawValue]		= String(format: "%d", diastolic)
			measurement[CIKeys.type.rawValue]			= CIMeasurementType.bloodpressure.name
			
			pMeasurements.append(measurement)

			index = index + 7
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		log.v ("\(ciUtilities.hexStringFrom(data)): \(mOutstandingCommand)")
		
		if let data = data {
			if (mOutstandingCommand != .readAllHistory) {
				if (data.count == 6) {
					if let headerB = codeType(rawValue: data[0]),
					   let responseB = codeType(rawValue: data[1]),
					   let ackB = codeType(rawValue: data[4]) {
						if ((headerB == .header) && (responseB == .response)) {
							let length = (Int(data[2]) << 8) + Int(data[3])
							if (length == (data.count - 4)) {
								switch (ackB) {
								case .nack		: log.e ("Do not know what to do with \(ackB)")
								case .ack		:
									switch (mOutstandingCommand) {
									case .clearAllHistory		:
										mConfigured = true
										self.allConfigured?()
									case .readAllHistory		: log.e ("Do not know what to do with \(mOutstandingCommand)")
									case .disconnect			: log.e ("Do not know what to do with \(mOutstandingCommand)")
									case .readUserIDandVersion	: log.e ("Do not know what to do with \(mOutstandingCommand)")
									case .writeNewUserID		: log.e ("Do not know what to do with \(mOutstandingCommand)")
									}
								case .response	: log.e ("Should not have gotten 'response' as the command")
								case .header	: log.e ("Should not have gotten 'header' as the command")
								}

							}
							else {
								log.e ("Do not know what to do, length of \(length) does not match length expected \(data.count - 4)")
							}
						}
					}
					else {
						log.e ("Do not know what to do, cannot one or more of get header, response, or ack/nack bytes")
					}
				}
				else {
					log.e ("Do not know what to do - no data...")
				}
			}
			else {
				// Multiple notifications will follow.  The first has the header/response/length, and command.  The rest are just
				// data bytes of additional measurements
				if let headerB = codeType(rawValue: data[0]),
				   let responseB = codeType(rawValue: data[1]),
				   let commandB = commandType(rawValue: data[4]) {
					if ((headerB == .header) && (responseB == .response) && (commandB == .readAllHistory)) {
						mMeasurementLength = (Int(data[2]) << 8) + Int(data[3])

						mMeasurementData.removeAll()
						mMeasurementData.append(data)
					}
				}
				else {
					mMeasurementData.append(data)
					
					if (mMeasurementData.count == (mMeasurementLength + 4)) {
						log.v ("All data received.  Process it! \(ciUtilities.hexStringFrom(mMeasurementData))")
						
						let checksumOK = ciUtilities.checkChecksum(mMeasurementData)
						
						if (checksumOK) {
							log.v ("Checksum OK.  Keep processing")
							let sampleData = mMeasurementData.subdata(in: Range(5...mMeasurementData.count - 2))
							
							log.v ("Sample Data: \(ciUtilities.hexStringFrom(sampleData)).  Length = \(sampleData.count)")
							
							mParseMeasurements(sampleData)
							
							clearAllHistory()
						}
						else {
							log.e ("Checksum not OK.  Do not process")
						}
					}
					else {
						log.v ("All data not received yet: \(mMeasurementData.count) of \(mMeasurementLength + 4)")
					}
				}
			}

		}
		else {
			log.e ("Do not know what to do with this - bad length")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		// do nothing...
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
			//mConfigured = true
			//self.allConfigured?()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mWriteCommand(_ data: Data) {
		log.v ("\(ciUtilities.hexStringFrom(data))")
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else { log.e ("Not connected - can't send") }
		}
		else { log.e ("characteristic or peripheral is nil") }
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func clearAllHistory() {
		var data	= Data()
		data.append(codeType.header.rawValue)				// header
		data.append(0xff)									// Device
		data.append(0x00)									// Length high
		data.append(0x02)									// Length low
		data.append(commandType.clearAllHistory.rawValue)	// Clear history
		data.append(ciUtilities.checksum(data))				// Checksum
		
		mOutstandingCommand = .clearAllHistory
		mWriteCommand(data)
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func readAllHistory() {
		var data	= Data()
		data.append(codeType.header.rawValue)				// header
		data.append(0xff)									// Device
		data.append(0x00)									// Length high
		data.append(0x08)									// Length low
		data.append(commandType.readAllHistory.rawValue)	// Read All history
		
		let calendar	= Calendar(identifier: .gregorian)
		let date		= Date()
		
		// extract date components from object
		let year				= UInt8(calendar.component(.year, from: date) - 2000)
		let month				= UInt8(calendar.component(.month, from: date))
		let day					= UInt8(calendar.component(.day, from: date))
		let hour				= UInt8(calendar.component(.hour, from: date))
		let minute				= UInt8(calendar.component(.minute, from: date))
		let second				= UInt8(calendar.component(.second, from: date))

		data.append(year)
		data.append(month)
		data.append(day)
		data.append(hour)
		data.append(minute)
		data.append(second)
		
		data.append(ciUtilities.checksum(data))				// Checksum
		
		mOutstandingCommand = .readAllHistory
		mWriteCommand(data)
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func disconnect() {
		var data	= Data()
		data.append(codeType.header.rawValue)				// header
		data.append(0xff)									// Device
		data.append(0x00)									// Length high
		data.append(0x02)									// Length low
		data.append(commandType.disconnect.rawValue)		// Disconnect
		data.append(ciUtilities.checksum(data))				// Checksum
		
		mOutstandingCommand = .disconnect
		mWriteCommand(data)

	}
}
