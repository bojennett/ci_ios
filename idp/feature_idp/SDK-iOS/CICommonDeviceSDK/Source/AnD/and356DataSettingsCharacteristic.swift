//
//  and356DataSettingsCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/22/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class and356DataSettingsCharacteristic: ci_obc_template {
	
	internal enum commandCode: UInt8 {
		case restartMeasurement	= 0xE0
		case allStoredData		= 0xE3
		case erase				= 0xE4
		case bleOTAKey			= 0xEF
		case latestData			= 0xE5
		case error				= 0x98
	}
	
	internal enum measurementState {
		case accepted			// Should be getting the 'command accepted' response
		case done				// Should be getting this before any measurements sent
		case reallyDone			// Should be getting this when all measurements sent
	}
	
	internal var mState				: measurementState	= .accepted
	internal var mHaveReceivedData	: Bool	= false
	
	override class var uuid		: CBUUID {
		return CBUUID(string: "cf1e9811-4fc0-ba70-a9ec-daf768530000")
	}

	var errorOccurred: (()->())?	// Something went wrong with the commands
	var allDone: (()->())?			// All measurements done
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		
		if ((characteristic.properties.contains(.indicate)) ||
			(characteristic.properties.contains(.indicateEncryptionRequired)) ||
			(characteristic.properties.contains(.notify)) ||
			(characteristic.properties.contains(.notifyEncryptionRequired))) {
			enableNotifications()
		}
		else {
			mConfigured	= true
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Do nothing")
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
	override func didUpdateValue(_ value: Data) {
		log.v ("\(ciUtilities.hexStringFrom(value))")
		
		if let command = commandCode(rawValue: value[0]) {
			switch (command) {
			case .restartMeasurement,
				 .latestData,
				 .bleOTAKey				:
				log.e ("\(command) unsupported")
				errorOccurred?()
				
			case .allStoredData			:
				if (value.count == 1) {
					log.v ("\(command) accepted.  State = \(mState)")

					switch (mState) {
					case .accepted		: mState = .done
					case .done,
						 .reallyDone	:
						log.e ("\(command) should not have happened here in \(mState)")
						errorOccurred?()
					}
				}
				else if (value.count == 2) {
					if (value[1] == 0x00) {
						log.v ("\(command) done.  State = \(mState)")
						
						switch (mState) {
						case .accepted		:
							log.e ("\(command) should not have happened here in \(mState)")
							errorOccurred?()
						case .done			:
							if (mHaveReceivedData) {
								log.v ("I was expecting 2 of these, but I already received some data, so I guess I'm actually really done")
								allDone?()
							}
							else {
								mState = .reallyDone
							}
						case .reallyDone	: allDone?()
						}

					}
					else {
						log.e ("\(command) failed with error code: \(String(format: "0x%02X", value[3]))")
						errorOccurred?()
					}
				}
				else {
					log.e ("\(command) failed (Incorrect length)")
					errorOccurred?()
				}
				
			case .erase:
				if (value.count == 5) {
					if ((value[1] == 0x24) && (value[2] == 0x06) && (value[3] == 0x37) && (value[4] == 0x66)) {
						log.v ("\(command) accepted")
						mConfigured	= true
					}
					else {
						log.e ("\(command) failed (Bytes do not match)")
						errorOccurred?()
					}
				}
				else if (value.count == 6) {
					if ((value[1] == 0x24) && (value[2] == 0x06) && (value[3] == 0x37) && (value[4] == 0x66) && (value[5] == 0x00)) {
						log.v ("\(command) done")
						mConfigured	= true
					}
					else {
						log.e ("\(command) failed (Bytes do not match)")
						errorOccurred?()
					}
				}
				else {
					log.e ("\(command) failed (Incorrect length)")
					errorOccurred?()
				}
				
			case .error					:
				if (value.count == 4) {
					if ((value[1] == 0x11) && (value[2] == 0x45)) {
						log.e ("\(command) failed with error code: \(String(format: "0x%02X", value[3]))")
						errorOccurred?()
					}
					else {
						log.e ("\(command) failed (Bytes do not match)")
						errorOccurred?()
					}
				}
				else {
					log.e ("\(command) failed (Incorrect length)")
					errorOccurred?()
				}
			}
		}
		else {
			log.e ("Do know know command: \(String(format: "0x%02X", value[0]))")
			errorOccurred?()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func erase() {
		log.v ("Send the 'erase' command")
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(commandCode.erase.rawValue)
				data.append(0x24)
				data.append(0x06)
				data.append(0x37)
				data.append(0x66)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("Not connected - can't send command")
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
	func getAllData() {
		log.v ("Send the 'get all data' command")
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			if (peripheral.state == .connected) {
				var data			= Data()
				data.append(commandCode.allStoredData.rawValue)
				peripheral.writeValue(data, for: characteristic, type: .withResponse)
			}
			else {
				log.e ("Not connected - can't send command")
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
	func haveReceivedData() { mHaveReceivedData = true }

}
