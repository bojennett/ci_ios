//
//  adfB06CustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB06CustomService: ci_obs_template {
	var measurementReceived: (()->())?
	
	internal static var customChar	= CBUUID(string: "CDEACB81-5235-4C07-8846-93A37EE6B86D".uppercased())
			
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "CDEACB80-5235-4C07-8846-93A37EE6B86D".uppercased()) }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (customChar)
		
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == adfB06CustomService.customChar) {
			return (true)
		}

		return (false)
	}
	
	internal var mNotificationChar	: adfB06Measurement?

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mNotificationChar	= adfB06Measurement()
		super.init()
		
		mNotificationChar?.received = { self.measurementReceived?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[ String : String ]] {
		if let characteristic = mNotificationChar { return (characteristic.getMeasurements()) }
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
		if (characteristic.uuid == adfB06CustomService.customChar) {
			log.v ("\(characteristic.uuid)")
			if let peripheral = pPeripheral {
				mNotificationChar?.didDiscover(peripheral, characteristic: characteristic)
			}
			else {
				log.e ("The peripheral doesn't exist - not discovering the characteristic")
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
			mNotificationChar?.didWriteValue()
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
		if (characteristic.uuid == adfB06CustomService.customChar) {
			log.v ("\(characteristic.uuid)")
		}
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
		
		if let value = characteristic.value {
			if (characteristic.uuid == adfB06CustomService.customChar) {
				mNotificationChar?.didUpdateValue(value)
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID()): \(ciUtilities.hexStringFrom(value))")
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
	func enableMeasurements() { mNotificationChar?.enableNotifications() }

}
