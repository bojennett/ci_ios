//
//  ci_obc_template.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/16/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class ci_obc_template {
	internal var pPeripheral		: CBPeripheral?
	internal var pCharacteristic	: CBCharacteristic?
	
	internal var pMeasurements		= [[ String : String ]]()
	internal var pAttributes		= [ String : String ]()
	
	internal var mConfigured		: Bool
	internal var mDiscovered		: Bool
	
	var allConfigured: (()->())?

	class var uuid		: CBUUID {
		log.e ("Don't know what to do here.  Perhaps need to override?")
		return org_bluetooth_service.generic_access.UUID
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		pAttributes		= [ String : String ]()
		pMeasurements	= [[ String : String ]]()
		mConfigured		= false
		mDiscovered		= false
	}
	
	func getAttributes() -> [ String : String ] { return pAttributes }
	func getMeasurements() -> [[ String : String ]] { return pMeasurements }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		pPeripheral		= peripheral
		pCharacteristic	= characteristic
		mDiscovered		= true
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateNotificationState(_ isNotifying: Bool) {
		if let characteristic = pCharacteristic {
			log.v ("\(characteristic.prettyID()) -> \(isNotifying)")
		}
		else {
			log.e ("No characteristic to update: \(isNotifying)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func read() {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			peripheral.readValue(for: characteristic)
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func isConfigured() -> Bool { return mConfigured }
	func isDiscovered() -> Bool { return mDiscovered }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func enableNotifications() {
		if let peripheral = pPeripheral, let characteristic = pCharacteristic {
			DispatchQueue.main.async {
				peripheral.setNotifyValue(true, for: characteristic)
			}
		}
		else { log.e ("Either peripheral or characteristic is nil") }
	}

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
	func didWriteValue() {
		if let characteristic = pCharacteristic {
			log.e("\(characteristic.uuid.uuidString.uppercased()): Don't know what to do.  Should override maybe?")
		}
		else {
			log.e("Missing characteristic: Don't know what to do.  Should override maybe?")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func didUpdateValue(_ value: Data) {
		if let characteristic = pCharacteristic {
			log.e("\(characteristic.uuid.uuidString.uppercased()): Don't know what to do.  Should override maybe?")
		}
		else {
			log.e("Missing characteristic: Don't know what to do.  Should override maybe?")
		}
	}

}

