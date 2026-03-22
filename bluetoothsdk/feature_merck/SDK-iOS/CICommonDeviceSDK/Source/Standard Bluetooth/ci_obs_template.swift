//
//  ci_obs_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/16/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class ci_obs_template {
	internal var pPeripheral		: CBPeripheral?
	internal var pPairing			: Bool

	internal var pMeasurements		: [[ String : String ]]
	internal var pAttributes		: [ String : String ]
	
	var allConfigured: (()->())?

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	class var scan_service		: CBUUID {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return org_bluetooth_service.generic_access.UUID
	}
	
	class func discover_characteristics() -> [ CBUUID ] {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return ([ CBUUID ]())
	}
	
	class func hit(_ characteristic: CBCharacteristic) -> Bool {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		pAttributes			= [ String : String ]()
		pMeasurements		= [[ String : String ]]()
		pPairing			= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	var configured: Bool { return false }
	func isConfigured() -> Bool { return false }

	func enableNotifications() {
		log.e ("Don't know what to do here.  Perhaps this needs to override?")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didConnect(_ peripheral: CBPeripheral, pairing : Bool) {
		pPeripheral	= peripheral
		pPairing	= pairing
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getAttributes() -> [ String : String ] { return (pAttributes) }
	func getMeasurements() -> [[ String : String ]] { return (pMeasurements) }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDisconnect() {
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		log.e ("\(characteristic.prettyID()): Don't know what to do here.  Perhaps this needs to override?")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didWriteValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			log.e ("\(characteristic.prettyID()): Don't know what to do here.  Perhaps this needs to override? \(value.hexString)")
		}
		else {
			log.e ("\(characteristic.prettyID()): Don't know what to do here.  Perhaps this needs to override? (No data)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			log.e ("\(characteristic.prettyID()): Don't know what to do here.  Perhaps this needs to override? (\(value.hexString)")
		}
		else {
			log.e ("\(characteristic.prettyID()): Don't know what to do here.  Perhaps this needs to override? (No data)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		log.e ("Don't know what to do here for \(characteristic.prettyID()).  Perhaps this needs to override? (No data)")
	}

}
