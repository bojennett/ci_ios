//
//  obs_body_composition.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/11/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class obs_body_composition: ci_obs_template {
	
	internal var mBodyCompositionFeatureCharacteristic		: obc_body_composition_feature?
	internal var mBodyCompositionMeasurementCharacteristic	: obc_body_composition_measurement?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.body_composition.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(obc_body_composition_feature.uuid)
		uuids.append(obc_body_composition_measurement.uuid)
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == obc_body_composition_feature.uuid) { return true }
		if (characteristic.uuid == obc_body_composition_measurement.uuid) { return true }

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
		mBodyCompositionFeatureCharacteristic		= obc_body_composition_feature()
		mBodyCompositionMeasurementCharacteristic	= obc_body_composition_measurement()

		super.init()		
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let bcf = mBodyCompositionFeatureCharacteristic { return (bcf.isConfigured()) }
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
		mBodyCompositionMeasurementCharacteristic?.enableNotifications()
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		if let features = mBodyCompositionFeatureCharacteristic {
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
		if let measurements = mBodyCompositionMeasurementCharacteristic {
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
			if (characteristic.uuid == obc_body_composition_feature.uuid) {
				mBodyCompositionFeatureCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
			}
			else if (characteristic.uuid == obc_body_composition_measurement.uuid) {
				mBodyCompositionMeasurementCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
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
		if (characteristic.uuid == obc_body_composition_measurement.uuid) {
			mBodyCompositionMeasurementCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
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
		if (characteristic.uuid == obc_body_composition_feature.uuid) { mBodyCompositionFeatureCharacteristic?.didWriteValue() }
		else if (characteristic.uuid == obc_body_composition_measurement.uuid) { mBodyCompositionMeasurementCharacteristic?.didWriteValue() }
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
			if (characteristic.uuid == obc_body_composition_feature.uuid) { mBodyCompositionFeatureCharacteristic?.didUpdateValue(value) }
			else if (characteristic.uuid == obc_body_composition_measurement.uuid) { mBodyCompositionMeasurementCharacteristic?.didUpdateValue(value) }
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
		}
	}
	
}
