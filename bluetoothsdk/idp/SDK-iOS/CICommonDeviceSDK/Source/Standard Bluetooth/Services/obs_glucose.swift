//
//  ogs_glucose.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_glucose: ci_obs_template {
	internal var mGlucoseFeaturesChar		: obc_glucose_features?
	internal var mGlucoseMeasurementsChar	: obc_glucose_measurement?
	internal var mRecordAccessPointChar		: obc_record_access_control_point?

	var okToDisconnect		: (()->())?
	var pairComplete		: (()->())?
	var measurementReceived	: (()->())?
		
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	fileprivate struct uuid {
		static let service			= org_bluetooth_service.glucose
		static let characteristics	= [
			org_bluetooth_characteristic.glucose_measurement,
			org_bluetooth_characteristic.glucose_feature,
			org_bluetooth_characteristic.record_access_control_point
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
			case .glucose_feature				: return true
			case .glucose_measurement			: return true
			case .record_access_control_point	: return true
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
		super.init()
		mGlucoseFeaturesChar		= obc_glucose_features()
		mGlucoseMeasurementsChar	= obc_glucose_measurement()
		mRecordAccessPointChar		= obc_record_access_control_point()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		if let char = mGlucoseFeaturesChar { return (char.getAttributes()) }
		else { return [ String : String ]() }
	}
	
	override func getMeasurements() -> [[ String : String ]] {
		if let char = mGlucoseMeasurementsChar { return (char.getMeasurements()) }
		else { return [[ String : String ]]() }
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
			case .glucose_measurement			:
				mGlucoseMeasurementsChar?.didDiscover(peripheral, characteristic: characteristic)
				mGlucoseMeasurementsChar?.enableNotifications()
			case .glucose_feature				:
				mGlucoseFeaturesChar?.didDiscover(peripheral, characteristic: characteristic)
				if (pPairing == true)	{ mGlucoseFeaturesChar?.read() }
			case .record_access_control_point	:
				mRecordAccessPointChar?.didDiscover(peripheral, characteristic: characteristic)
				if (pPairing == false)	{ mRecordAccessPointChar?.enableNotifications() }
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
			case .glucose_feature: 				break
			case .glucose_measurement:			mGlucoseMeasurementsChar?.didWriteValue()
			case .record_access_control_point:	mRecordAccessPointChar?.didWriteValue()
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .glucose_feature: 				break
			case .glucose_measurement:			mGlucoseMeasurementsChar?.didUpdateNotificationState(characteristic.isNotifying)
			case .record_access_control_point:	mRecordAccessPointChar?.didUpdateNotificationState(characteristic.isNotifying)
			default:
				log.e ("Unknown: \(enumUUID) \(characteristic.isNotifying)")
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
				case .glucose_measurement			:
					mGlucoseMeasurementsChar?.didUpdateValue(value)
					if (pPairing == false) {
						DispatchQueue.main.async { self.measurementReceived?() }
					}
				case .glucose_feature				:
					mGlucoseFeaturesChar?.didUpdateValue(value)
					if (self.pPairing == true) {
						DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: { // give time for clock to be updated
							self.pairComplete?()
							self.okToDisconnect?()
						})
					}

				case .record_access_control_point	:
					mRecordAccessPointChar?.didUpdateValue(value)
					if (mRecordAccessPointChar?.completed == true) {
						DispatchQueue.main.async { self.okToDisconnect?() }
					}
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
}
