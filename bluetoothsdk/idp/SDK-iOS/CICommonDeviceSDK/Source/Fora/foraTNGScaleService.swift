//
//  forTNGScaleService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraTNGScaleService: ci_obs_template {
	var measurementReceived: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "00001523-1212-efde-1523-785feabcd123".uppercased()) }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (foraTNGScaleCharacteristic.uuid)

		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == foraTNGScaleCharacteristic.uuid) {
			return (true)
		}

		return (false)
	}
	
	internal var mCharacteristic	: foraTNGScaleCharacteristic?
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCharacteristic	= foraTNGScaleCharacteristic()
		super.init()
		
		mCharacteristic?.received = { self.measurementReceived?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[ String : String ]] {
		if let characteristic = mCharacteristic { return (characteristic.getMeasurements()) }
		return ([[ String : String]]())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		if let characteristic = mCharacteristic { return (characteristic.getAttributes()) }
		return ([ String : String]())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let characteristic = mCharacteristic { return (characteristic.isConfigured()) }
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
		if (characteristic.uuid == foraTNGScaleCharacteristic.uuid) {
			log.v ("\(foraTNGScaleCharacteristic.uuid.uuidString.uppercased())")
			if let peripheral = pPeripheral {
				mCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				mCharacteristic?.enableNotifications()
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		if (characteristic.uuid == foraTNGScaleCharacteristic.uuid) {
			log.v ("\(foraTNGScaleCharacteristic.uuid.uuidString.uppercased())")
			mCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			if (pPairing == true) {
				mCharacteristic?.pair()
			}
			else {
				mCharacteristic?.measure()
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if (characteristic.uuid == foraP20BCharacteristic.uuid) {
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
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			if (characteristic.uuid == foraTNGScaleCharacteristic.uuid) {
				mCharacteristic?.didUpdateValue(value)
			}
			else {
				log.v ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.v ("\(characteristic.prettyID()): No data")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
		mCharacteristic?.didDisconnect()
	}
	
}
