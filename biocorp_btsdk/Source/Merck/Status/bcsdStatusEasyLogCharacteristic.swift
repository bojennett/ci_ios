//
//  bcsdStatusEasyLogCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/7/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdStatusEasyLogCharacteristic: bcsd_char_template {

	internal enum internalStateType: UInt8 {
		case deviceNotReadyToBegin		= 0x00
		case deviceReadyToBegin			= 0x01
		case doseSettingInProgress		= 0x02
		case injectionInProgress		= 0x03
		case knobWaiting0				= 0x04
		case autoCalibration			= 0x05
		case offsetRequireRefresh		= 0x06
		case errorDetected				= 0x07
		case magneticFieldTooStrong		= 0x08
		case notAssembledCorrectly		= 0x09
		case notMounted					= 0x0A
		
		var title: String {
			switch (self) {
			case .deviceNotReadyToBegin		: return ("Device Not Ready to Begin")
			case .deviceReadyToBegin		: return ("Device Ready to Begin")
			case .doseSettingInProgress		: return ("Dose Setting in Progress")
			case .injectionInProgress		: return ("Injection in Progress")
			case .knobWaiting0				: return ("Knob Waiting 0")
			case .autoCalibration			: return ("Autocalibration")
			case .offsetRequireRefresh		: return ("Offset Requires Refresh")
			case .errorDetected				: return ("Error Detected")
			case .magneticFieldTooStrong	: return ("Magnetic Field Too Strong")
			case .notAssembledCorrectly		: return ("Not Assembled Correctly")
			case .notMounted				: return ("Not Mounted")
			}
		}
	}
	
	var status: ((_ mounted: Bool)->())?

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class var uuid		: CBUUID { return CBUUID(string: "E3A1") }
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			//log.v ("Encrypted Data: \(data.hexString)")
			let decryptedData = bcsdUtilities.decrypt(data, key: key, seed: seed)
			
			if let decryptedData = decryptedData {
				log.v ("Decrypted data: \(decryptedData.hexString)")
				let crc = bcsdUtilities.getCRC(decryptedData)
				
				if (crc == 0) {
					pAddRawEntry(decryptedData, stripCRC: false)
					if (self.pConfigured == false) { log.v ("Configured") }
					self.pConfigured = true
					
					let position = 0
					
					// Read flags.
					//let flags0					= decryptedData[position]
					//let temperaturePresent		= ((flags0 & 0x01) != 0)
					//let mountingIDPresent		= ((flags0 & 0x02) != 0)
					
					//let flags1					= decryptedData[position + 1]
					//let permissions0			= decryptedData[position + 2]
					//let permissions1			= decryptedData[position + 3]
					
					let internalState			= decryptedData[position + 4]
					if let internalStateEnum = internalStateType(rawValue: internalState) {
						log.v ("State -> \(internalStateEnum.title) [ \(String(format: "0x%02X", internalState)) ]")
						switch (internalStateEnum) {
						case .deviceNotReadyToBegin		: self.status?(false)
						case .deviceReadyToBegin		: self.status?(true)
						case .doseSettingInProgress		: break
						case .injectionInProgress		: self.status?(true)
						case .knobWaiting0				: break
						case .autoCalibration			: break
						case .offsetRequireRefresh		: break
						case .errorDetected				: break
						case .magneticFieldTooStrong	: break
						case .notAssembledCorrectly		: break
						case .notMounted				: self.status?(false)
						}
					}
					else {
						log.w ("Unknown State -> \(String(format: "0x%02X", internalState))")
					}
					
					self.complete?(pRawData)
				}
				else {
					log.e ("Bad CRC received: \(String(format: "0x%04X", crc))")
					self.failed?()
				}
			}
			else {
				log.e ("Decryption failed")
				self.failed?()
				return
			}
		}
		else {
			log.e ("No data received")
			self.failed?()
		}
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
			log.v ("Indications enabled")
			self.read()
		}
	}
}
