//
//  ml800CmdService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class ml800CmdService: ci_obs_template {
	
	internal var mFFF2Configured	: Bool = false
	internal var mFFF3Configured	: Bool = false
	
	internal var mCommandCharacteristic	: ml800CmdCharacteristic?

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal struct uuid {
		static let service			= CBUUID(string: "FFF0")
		static let characteristics	= [
			CBUUID(string: "FFF1"),
			CBUUID(string: "FFF2"),
			CBUUID(string: "FFF3"),
		]
	}

	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID {
		return uuid.service
	}
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return (uuid.characteristics)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		for thisCharacteristic in uuid.characteristics {
			if (thisCharacteristic == characteristic.uuid) { return true }
		}
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCommandCharacteristic = ml800CmdCharacteristic()
		super.init()
	
		mCommandCharacteristic?.allConfigured = {
			if (self.isConfigured()) { self.allConfigured?() }
		}

	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let commandCharacteristic = mCommandCharacteristic {
			return (commandCharacteristic.isConfigured() && mFFF2Configured && mFFF3Configured)
		}
		
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[String : String]] {
		if let commandCharacteristic = mCommandCharacteristic { return (commandCharacteristic.getMeasurements()) }
		
		return ([[ String : String ]]())
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		log.v ("\(characteristic.prettyID())")
		
		guard let peripheral = pPeripheral else {
			log.e ("(Missing Peripheral)")
			return
		}
				
		switch characteristic.uuid {
		case uuid.characteristics[0]:
			peripheral.setNotifyValue(true, for: characteristic)
			mCommandCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
			//mCommandCharacteristic?.read()
			//mCommandCharacteristic?.enableNotifications()
		case uuid.characteristics[1]: peripheral.setNotifyValue(true, for: characteristic)
		case uuid.characteristics[2]: peripheral.setNotifyValue(true, for: characteristic)
		default:
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case uuid.characteristics[0]: mCommandCharacteristic?.didWriteValue()
		case uuid.characteristics[1]: log.v ("Hit (FFF2): \(characteristic.prettyID())")
		case uuid.characteristics[2]: log.v ("Hit (FFF3): \(characteristic.prettyID())")
		default:
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			switch characteristic.uuid {
			case uuid.characteristics[0]: mCommandCharacteristic?.didUpdateValue(characteristic.value)
			case uuid.characteristics[1]: log.v ("Hit (FFF2): \(characteristic.prettyID()) - \(value.hexString)")
			case uuid.characteristics[2]: log.v ("Hit (FFF3): \(characteristic.prettyID()) - \(value.hexString)")
			default:
				log.e ("UNKNOWN: \(characteristic.prettyID()) - \(value.hexString)")
			}
		}
		else {
			log.e ("No data returned.  Cannot continue")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		log.v ("\(characteristic.prettyID())")
		
		switch characteristic.uuid {
		case uuid.characteristics[0]:
			mCommandCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			mCommandCharacteristic?.readAllHistory()	// After read, clearing of history is done...
		case uuid.characteristics[1]: mFFF2Configured = true
		case uuid.characteristics[2]: mFFF3Configured = true
		default:
			log.e ("Unknown: \(characteristic.prettyID())")
		}
		
		if (isConfigured()) { self.allConfigured?() }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func disconnect() {
		mCommandCharacteristic?.disconnect()
	}
}
