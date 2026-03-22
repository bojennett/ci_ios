//
//  obs_heart_rate.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obs_heart_rate: ci_obs_template {
	
	internal var mHeartRateMesaruementCharacteristic		: obc_heart_rate_measurement?
	internal var mBodySensorLocationCharacteristic			: obc_body_sensor_location?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.heart_rate.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(org_bluetooth_characteristic.heart_rate_measurement.UUID)
		uuids.append(org_bluetooth_characteristic.body_sensor_location.UUID)
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .heart_rate_measurement	: return true
			case .body_sensor_location		: return true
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
		mHeartRateMesaruementCharacteristic		= obc_heart_rate_measurement()
		mBodySensorLocationCharacteristic		= obc_body_sensor_location()

		super.init()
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
		
		if let type = mHeartRateMesaruementCharacteristic {
			for (key, attribute) in type.getAttributes() {
				pAttributes[key] = attribute
			}
		}

		if let type = mBodySensorLocationCharacteristic {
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
		if let measurement = mHeartRateMesaruementCharacteristic {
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
	override func isConfigured() -> Bool {
		if let location = mBodySensorLocationCharacteristic {
			return (location.isConfigured())
		}
		
		return (false)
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
				case .heart_rate_measurement:
					mHeartRateMesaruementCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					if (pPairing == false) {
						mHeartRateMesaruementCharacteristic?.enableNotifications()
					}
				case .body_sensor_location:
					mBodySensorLocationCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
					mBodySensorLocationCharacteristic?.read()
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
			case .heart_rate_measurement:	mHeartRateMesaruementCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			case .body_sensor_location:		mBodySensorLocationCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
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
				case .heart_rate_measurement:	mHeartRateMesaruementCharacteristic?.didUpdateValue(value)
				case .body_sensor_location:		mBodySensorLocationCharacteristic?.didUpdateValue(value)
				default:						log.e ("Unknown: \(enumUUID): \(ciUtilities.hexStringFrom(value))")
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
