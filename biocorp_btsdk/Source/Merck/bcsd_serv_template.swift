//
//  bcsd_serv_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/10/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsd_serv_template {
	internal var pPeripheral		: CBPeripheral?
	internal var pPairing			: Bool
	
	internal var pRawData			: [ bcsdRawDatum ]
	
	var failed						: (()->())?
	var complete					: (([ bcsdRawDatum ])->())?
	
	var configured					: Bool { return false }
	var discovered					: Bool { return false }
	
	var currentDUID					: Int = 0
	
	var pKey						: Data = Data()
	var pSeed						: Data = Data()

	var key							: Data {
		set {
			log.e ("Don't know what to do here.  Perhaps need to override?")
		}
		get {
			return (pKey)
		}
	}
	
	var seed						: Data {
		set {
			log.e ("Don't know what to do here.  Perhaps need to override?")
		}
		get {
			return (pSeed)
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	class var scan_service		: CBUUID {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return CBUUID()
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
		pRawData			= [ bcsdRawDatum ]()
		pPairing			= false
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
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
	func didDisconnect() {
		log.e ("don't know what to do here.  Perhaps this needs to override?")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		log.e ("\(characteristic.prettyID): Don't know what to do here.  Perhaps this needs to override?")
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
			log.e ("\(characteristic.prettyID): Don't know what to do here.  Perhaps this needs to override? \(value.hexString)")
		}
		else {
			log.e ("\(characteristic.prettyID): Don't know what to do here.  Perhaps this needs to override? (No data)")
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
			log.e ("\(characteristic.prettyID): Don't know what to do here.  Perhaps this needs to override? (\(value.hexString)")
		}
		else {
			log.e ("\(characteristic.prettyID): Don't know what to do here.  Perhaps this needs to override? (No data)")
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
		log.e ("Don't know what to do here for \(characteristic.prettyID).  Perhaps this needs to override? (No data)")
	}
}
