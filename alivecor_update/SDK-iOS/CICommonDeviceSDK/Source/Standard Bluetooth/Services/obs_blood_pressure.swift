//
//  obs_blood_pressure.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_blood_pressure: ci_obs_template {
	internal var mMeasurementCharacteristic	: obc_blood_pressure_measurement?
	internal var mFeatureCharacteristic		: obc_blood_pressure_feature?
	internal var mDateTimeCharacteristic	: obc_date_time?
	
	internal var mHasDateTimeCharacteristic	: Bool

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	fileprivate struct uuid {
		static let service			= org_bluetooth_service.blood_pressure
		static let characteristics	= [
			org_bluetooth_characteristic.blood_pressure_feature,
			org_bluetooth_characteristic.blood_pressure_measurement,
			org_bluetooth_characteristic.date_time
		]
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return uuid.service.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		for thisCharacteristic in uuid.characteristics {
			uuids.append(thisCharacteristic.UUID)
		}

		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .blood_pressure_measurement	: return true
			case .blood_pressure_feature		: return true
			case .date_time						: return true
			default: return false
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
		mFeatureCharacteristic		= obc_blood_pressure_feature()
		mMeasurementCharacteristic	= obc_blood_pressure_measurement()
		mDateTimeCharacteristic		= obc_date_time()
		
		mHasDateTimeCharacteristic	= false

		super.init()
	}
	
	convenience init(hasDateTimeCharacteristic: Bool) {
		self.init()
		
		mHasDateTimeCharacteristic	= hasDateTimeCharacteristic
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		if let featureChar = mFeatureCharacteristic {
			return featureChar.getAttributes()
		}
		return ([ String : String ]())
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[ String : String ]] {
		if let measurementChar = mMeasurementCharacteristic {
			return measurementChar.getMeasurements()
		}
		
		return ([[ String : String ]]())
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let featureChar = mFeatureCharacteristic {
			return featureChar.isConfigured()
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
	override func didDisconnect() {
		log.v ("")
		mFeatureCharacteristic?.didDisconnect()
		mMeasurementCharacteristic?.didDisconnect()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		guard let peripheral = pPeripheral else {
			log.e ("didDiscoverCharacteristic: (Missing Peripheral)")
			return
		}
		
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .blood_pressure_feature:
				mFeatureCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				if (pPairing) { mFeatureCharacteristic?.read() }
			case .blood_pressure_measurement:
				mMeasurementCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
			case .date_time:
				mDateTimeCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				mDateTimeCharacteristic?.read()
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .blood_pressure_feature		: mFeatureCharacteristic?.didWriteValue()
			case .blood_pressure_measurement	: mMeasurementCharacteristic?.didWriteValue()
			case .date_time						: mDateTimeCharacteristic?.didWriteValue()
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
				case .blood_pressure_feature		: mFeatureCharacteristic?.didUpdateValue(value)
				case .blood_pressure_measurement	: mMeasurementCharacteristic?.didUpdateValue(value)
				case .date_time						: mDateTimeCharacteristic?.didUpdateValue(value)
				default:
					log.e ("Unknown: \(enumUUID)")
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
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
			switch (enumUUID) {
			case .blood_pressure_feature		: mFeatureCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			case .blood_pressure_measurement	: mMeasurementCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			case .date_time						: mDateTimeCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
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
	// Enables stored measurements to be sent
	//
	//--------------------------------------------------------------------------------
	func enableMeasurements() { mMeasurementCharacteristic?.enableNotifications() }
}
