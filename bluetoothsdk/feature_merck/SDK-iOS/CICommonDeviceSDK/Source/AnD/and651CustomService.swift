//
//  and651CustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 12/1/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class and651CustomService: ci_obs_template {
	
	internal var mCharacteristic	: and651CustomCharacteristic?

	//--------------------------------------------------------------------------------
	//
	// Characteristic UUIDs
	//
	//--------------------------------------------------------------------------------
	internal static let measurement = "233bf001-5a34-1b6d-975c-000d5690abe4".uppercased()

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (measurement == characteristic.prettyID()) { return true }
				
		return false
	}
	
	override class var scan_service		: CBUUID { return CBUUID(string: "233BF000-5A34-1B6D-975C-000D5690ABE4") }

	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (CBUUID(string: measurement))		
		return (uuids)
	}


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCharacteristic = and651CustomCharacteristic()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Only enable the notifications (measurments) when not pairing.  Only enable
	// reading of attributes when pairing
	//
	//--------------------------------------------------------------------------------	
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let peripheral = pPeripheral {
			if (and651CustomService.measurement == characteristic.prettyID()) {
				mCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No peripheral for \(characteristic.prettyID())")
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
		if (and651CustomService.measurement == characteristic.prettyID()) {
			mCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
		}
		else {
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
			if (and651CustomService.measurement == characteristic.prettyID()) {
				mCharacteristic?.didUpdateValue(value)
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data: \(characteristic.prettyID())")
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
		if (and651CustomService.measurement == characteristic.prettyID()) {
			mCharacteristic?.didWriteValue()
		}
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Commands
	//
	//--------------------------------------------------------------------------------
	func writeTimeCommand() { mCharacteristic?.writeTimeCommand() }
	func setBufferSize(_ entries: Int) { mCharacteristic?.setBufferSize(entries) }
	func writeEnableAllData() { mCharacteristic?.writeEnableAllData() }
	func writeDisconnect() { mCharacteristic?.writeDisconnect(); }


}
