//
//  obs_health_thermometer.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obs_health_thermometer: ci_obs_template {
	
	internal var mTemperatureMeasurementCharacteristic		: obc_temperature_measurement?
	internal var mIntermediateTemperatureCharacteristic		: obc_temperature_measurement?
	internal var mTemperatureTypeCharacteristic				: obc_temperature_type?
	internal var mMeasurementIntervalCharacteristic			: obc_measurement_interval?
	
	internal var mTemperatureTypeConfigured					: Bool
	internal var mMeasurementIntervalConfigured				: Bool
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.health_thermometer.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(org_bluetooth_characteristic.temperature_measurement.UUID)
		uuids.append(org_bluetooth_characteristic.intermediate_temperature.UUID)
		uuids.append(org_bluetooth_characteristic.measurement_interval.UUID)
		uuids.append(org_bluetooth_characteristic.temperature_type.UUID)
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .temperature_measurement	: return true
			case .intermediate_temperature	: return true
			case .measurement_interval		: return true
			case .temperature_type			: return true
			default							: return false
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
		mTemperatureMeasurementCharacteristic	= obc_temperature_measurement()
		mIntermediateTemperatureCharacteristic	= obc_temperature_measurement()
		mTemperatureTypeCharacteristic			= obc_temperature_type()
		mMeasurementIntervalCharacteristic		= obc_measurement_interval()
		
		mTemperatureTypeConfigured				= false
		mMeasurementIntervalConfigured			= false

		super.init()
		
		mTemperatureTypeCharacteristic?.allConfigured = {
			self.mTemperatureTypeConfigured		= true
			self.mCheckConfigured()
		}
		
		mMeasurementIntervalCharacteristic?.allConfigured = {
			self.mMeasurementIntervalConfigured		= true
			self.mCheckConfigured()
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
		pAttributes.removeAll()
		
		if let type = mTemperatureTypeCharacteristic {
			for (key, attribute) in type.getAttributes() {
				pAttributes[key] = attribute
			}
		}

		if let type = mMeasurementIntervalCharacteristic {
			for (key, attribute) in type.getAttributes() {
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
	override func getMeasurements() -> [[String : String]] {
		if let measurement = mTemperatureMeasurementCharacteristic {
			pMeasurements.append(contentsOf: measurement.getMeasurements())
		}
		
		return (pMeasurements)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckConfigured() {
		if ((mTemperatureTypeConfigured == true) && (mMeasurementIntervalConfigured == true)) {
			self.allConfigured?()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Only enable the notifications (measurments) when not pairing.  Only enable
	// reading of atrributes when pairing
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let peripheral = pPeripheral {
			if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				log.v ("didDiscoverCharacteristic: \(enumUUID)")
				switch enumUUID {
				case .temperature_measurement:
					mTemperatureMeasurementCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					if (pPairing == false) {
						mTemperatureMeasurementCharacteristic?.enableNotifications()
					}
				case .intermediate_temperature:
					mIntermediateTemperatureCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					if (pPairing == false) {
						mIntermediateTemperatureCharacteristic?.enableNotifications()
					}
				case .temperature_type:
					mTemperatureTypeCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					if (pPairing == true) {
						mTemperatureTypeCharacteristic?.read()
					}
				case .measurement_interval:
					mMeasurementIntervalCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					if (pPairing == true) {
						mMeasurementIntervalCharacteristic?.read()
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
			case .temperature_measurement:	mTemperatureMeasurementCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			case .intermediate_temperature:	mIntermediateTemperatureCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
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
				case .temperature_measurement:	mTemperatureMeasurementCharacteristic?.didUpdateValue(value)
				case .temperature_type:			mTemperatureTypeCharacteristic?.didUpdateValue(value)
				case .intermediate_temperature:	mIntermediateTemperatureCharacteristic?.didUpdateValue(value)
				case .measurement_interval:		mMeasurementIntervalCharacteristic?.didUpdateValue(value)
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
