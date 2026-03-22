//
//  omronCustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/10/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class omronCustomService: ci_obs_template {
	
	//internal var mGlucoseRecordAccessControlPoint: ci_obc_template?
	internal var mCustomCharacteristic8ff: omronCustomChar8ff?
	//internal var mCustomCharacteristic2: ci_obc_template?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID {
		return CBUUID(string: "5DF5E817-A945-4F81-89C0-3D4E9759C07C")
	}
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ omronCustomChar8ff.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == omronCustomChar8ff.uuid) { return true }
		return (false)
	}

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCustomCharacteristic8ff = omronCustomChar8ff()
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
		if let customCharacteristic8ff = mCustomCharacteristic8ff {
			return (customCharacteristic8ff.isConfigured())
		}
		
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[String : String]] {
		if let customCharacteristic8ff = mCustomCharacteristic8ff { return (customCharacteristic8ff.getMeasurements()) }
		
		return ([[ String : String ]]())
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		log.v ("\(characteristic.prettyID())")
		
		guard let peripheral = pPeripheral else {
			log.e ("(Missing Peripheral)")
			return
		}
				
		switch characteristic.uuid {
		case omronCustomChar8ff.uuid:
			peripheral.setNotifyValue(true, for: characteristic)
			mCustomCharacteristic8ff?.didDiscover(peripheral, characteristic: characteristic)
		default:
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
		switch characteristic.uuid {
		case omronCustomChar8ff.uuid: mCustomCharacteristic8ff?.didWriteValue()
		default:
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
		switch characteristic.uuid {
		case omronCustomChar8ff.uuid: mCustomCharacteristic8ff?.didUpdateValue(characteristic.value)
		default:
			log.e ("UNKNOWN: \(characteristic.prettyID()) - \(ciUtilities.hexStringFrom(characteristic.value))")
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
		log.v ("\(characteristic.prettyID())")
		
		switch characteristic.uuid {
		case omronCustomChar8ff.uuid: mCustomCharacteristic8ff?.didUpdateNotificationState(characteristic.isNotifying)
		default:
			log.e ("Unknown: \(characteristic.prettyID())")
		}		
	}
}
