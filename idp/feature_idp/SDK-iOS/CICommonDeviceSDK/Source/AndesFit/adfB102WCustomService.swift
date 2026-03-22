//
//  adfB102WCustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/28/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB102WCustomService: ci_obs_template {
	var measurementReceived: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	// Characteristic UUIDs
	//
	//--------------------------------------------------------------------------------
	enum customCharUUID: String {
		case fff1			= "FFF1"
		case fff2			= "FFF2"
		case fff3			= "FFF3"
		case measurement	= "FFF4"
		case fff5			= "FFF5"
		case fff6			= "FFF6"
		
		var uuid: CBUUID {
			return CBUUID(string: self.rawValue)
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "FFF0".uppercased()) }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (customCharUUID.fff1.uuid)
		uuids.append (customCharUUID.fff2.uuid)
		uuids.append (customCharUUID.fff3.uuid)
		uuids.append (customCharUUID.measurement.uuid)
		uuids.append (customCharUUID.fff5.uuid)
		uuids.append (customCharUUID.fff6.uuid)

		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let _ = customCharUUID(rawValue: characteristic.prettyID()) {
			return (true)
		}

		return (false)
	}
	
	internal var mMeasurementChar	: adfB102WMeasurementCharacteristic?

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mMeasurementChar	= adfB102WMeasurementCharacteristic()
		super.init()
		
		mMeasurementChar?.received = { self.measurementReceived?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[ String : String ]] {
		if let characteristic = mMeasurementChar { return (characteristic.getMeasurements()) }
		return ([[ String : String]]())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let enumUUID = customCharUUID(rawValue: characteristic.prettyID()) {
			if (enumUUID == customCharUUID.measurement) {
				if let peripheral = pPeripheral {
					mMeasurementChar?.didDiscover(peripheral, characteristic: characteristic)
				}
				else {
					log.e ("The peripheral doesn't exist - not discovering the characteristic")
				}
			}
			else {
				log.v ("didDiscoverCharacteristic: \(enumUUID) - do nothing")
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
		if (characteristic.uuid == adfB06CustomService.customChar) {
			mMeasurementChar?.didWriteValue()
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
			if let enumUUID = customCharUUID(rawValue: characteristic.prettyID()) {
				if (enumUUID == customCharUUID.measurement) {
					mMeasurementChar?.didUpdateValue(value)
				}
				else {
					log.v ("\(enumUUID) - do nothing")
				}
			}
		}		
		else {
			log.v ("\(characteristic.prettyID()): No data")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Enables stored measurements to be sent
	//
	//--------------------------------------------------------------------------------
	func enableMeasurements() { mMeasurementChar?.enableNotifications() }

}
