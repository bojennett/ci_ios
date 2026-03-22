//
//  obs_weight_scale.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/30/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obs_weight_scale: ci_obs_template {
	
	internal var mWeightScaleFeatureCharacteristic		: obc_weight_scale_feature?
	internal var mWeightMeasurementCharacteristic		: obc_weight_measurement?
	internal var mDateTimeCharacteristic				: obc_date_time?
	
	internal var mWeightScaleFeatureConfigured			: Bool
	internal var mDateTimeConfigured					: Bool
	internal var mHasDateTimeCharacteristic				: Bool

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.weight_scale.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(org_bluetooth_characteristic.weight_scale_feature.UUID)
		uuids.append(org_bluetooth_characteristic.weight_measurement.UUID)
		uuids.append(org_bluetooth_characteristic.date_time.UUID)
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .weight_scale_feature	: return true
			case .weight_measurement	: return true
			case .date_time				: return true
			default						: return false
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
	internal func mCheckReady() {
		if (mHasDateTimeCharacteristic) {
			if ((mWeightScaleFeatureConfigured == true) && (mDateTimeConfigured == true)) {
				self.allConfigured?()
			}
		}
		else {
			if (mWeightScaleFeatureConfigured == true) { self.allConfigured?() }
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mWeightMeasurementCharacteristic	= obc_weight_measurement()
		mWeightScaleFeatureCharacteristic	= obc_weight_scale_feature()
		mDateTimeCharacteristic				= obc_date_time()

		mWeightScaleFeatureConfigured		= false
		mDateTimeConfigured					= false
		mHasDateTimeCharacteristic			= false

		super.init()
		
		mWeightScaleFeatureCharacteristic?.allConfigured = {
			log.v ("mWeightScaleFeatureCharacteristic: allConfigured")
			self.mWeightScaleFeatureConfigured	 = true
			self.mCheckReady()
		}
		
		mDateTimeCharacteristic?.allConfigured = {
			log.v ("mDateTimeCharacteristic: allConfigured")
			self.mDateTimeConfigured	 		= true
			self.mCheckReady()
		}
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
	override func isConfigured() -> Bool {
		if (mHasDateTimeCharacteristic) {
			if ((mWeightScaleFeatureConfigured == true) && (mDateTimeConfigured == true)) { return true }
		}
		else {
			if (mWeightScaleFeatureConfigured == true) { return true }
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
	func enableMeasurement() {
		mWeightMeasurementCharacteristic?.enableNotifications()
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		if let features = mWeightScaleFeatureCharacteristic {
			return features.getAttributes()
		}
		
		return ([String : String]())	// Couldn't find the features char
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[String : String]] {
		if let measurements = mWeightMeasurementCharacteristic {
			return measurements.getMeasurements()
		}
		
		return ([[String : String]]())	// Couldn't find the measurements char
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
				case .weight_scale_feature:	mWeightScaleFeatureCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				case .weight_measurement:	mWeightMeasurementCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				case .date_time:			mDateTimeCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				default:
					log.e ("Unknown: \(enumUUID)")
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("Do not have peripheral for \(characteristic.prettyID())")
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
			case .weight_measurement:	mWeightMeasurementCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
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
			switch enumUUID {
			case .date_time:	mDateTimeCharacteristic?.didWriteValue()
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
				switch enumUUID {
				case .weight_scale_feature:	mWeightScaleFeatureCharacteristic?.didUpdateValue(value)
				case .weight_measurement:	mWeightMeasurementCharacteristic?.didUpdateValue(value)
				case .date_time:			mDateTimeCharacteristic?.didUpdateValue(value)
				default:					log.e ("Unknown: \(enumUUID): \(ciUtilities.hexStringFrom(value))")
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
	
}
