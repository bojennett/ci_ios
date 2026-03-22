//
//  obs_battery_service.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_battery_service: ci_obs_template {
	var percentage					: Int
	
	internal var mBatteryLevelCharacteristic	: obc_battery_level?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.battery_service.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(org_bluetooth_characteristic.battery_level.UUID)
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .battery_level	: return true
			default				: return false
			}
		}
		
		return false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		percentage			= 0
		mBatteryLevelCharacteristic	= obc_battery_level()
		super.init()
		
		mBatteryLevelCharacteristic?.allConfigured = {
			self.allConfigured?()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		if let characteristic = mBatteryLevelCharacteristic {
			for (key, attribute) in characteristic.getAttributes() {
				pAttributes[key] = attribute
			}
		}

		return (pAttributes)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let level = mBatteryLevelCharacteristic {
			return level.isConfigured()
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
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let peripheral = pPeripheral {
			if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				switch enumUUID {
				case .battery_level:
					mBatteryLevelCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					mBatteryLevelCharacteristic?.read()
					mBatteryLevelCharacteristic?.enableNotifications()
				default:
					log.e ("Uknown: \(enumUUID)")
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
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
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch enumUUID {
			case .battery_level:
				mBatteryLevelCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			default:
				log.e ("Unknown: \(enumUUID)")
			}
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
			if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				switch (enumUUID) {
				case .battery_level: mBatteryLevelCharacteristic?.didUpdateValue(value)
				default:
					log.e ("Unknown: \(enumUUID)")
				}
			}
			else {
				log.e ("Unknown \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
		}
	}
	
}
