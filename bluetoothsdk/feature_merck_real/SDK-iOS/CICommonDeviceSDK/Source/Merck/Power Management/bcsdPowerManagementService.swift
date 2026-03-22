//
//  bcsdPowerManagementService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdPowerManagementService: bcsd_serv_template {
	
	internal var mPowerManagementValuesCharacteristic	: bcsdPowerManagementValuesCharacteristic

	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mPowerManagementValuesCharacteristic.rawData)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E340") }

	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdPowerManagementValuesCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdPowerManagementValuesCharacteristic.hit(characteristic)) { return true }

		return false
	}
	
	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mPowerManagementValuesCharacteristic = bcsdPowerManagementValuesCharacteristic()
		super.init()
		
		mPowerManagementValuesCharacteristic.failed = { self.failed?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		return (mPowerManagementValuesCharacteristic.getAttributes())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func enableNotifications() {
		mPowerManagementValuesCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mPowerManagementValuesCharacteristic.configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdPowerManagementValuesCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mPowerManagementValuesCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			}
			else { log.e ("Peripheral is nil, cannot configure characteristic") }
			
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdPowerManagementValuesCharacteristic.uuid: mPowerManagementValuesCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
		if let value = characteristic.value {
			switch characteristic.uuid {
			case bcsdPowerManagementValuesCharacteristic.uuid: mPowerManagementValuesCharacteristic.didUpdateValue(value)
			default:
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID())")
		}
	}

}
