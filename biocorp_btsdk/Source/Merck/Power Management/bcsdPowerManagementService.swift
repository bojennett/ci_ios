//
//  bcsdPowerManagementService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdPowerManagementService: bcsd_serv_template {
	
	var battery: ((_ raw_data: [ bcsdRawDatum ], _ charger_plugged: Bool, _ charging: Bool, _ low_battery: Bool, _ full_battery: Bool)->())?

	internal var mPowerManagementValuesCharacteristic	: bcsdPowerManagementValuesCharacteristic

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
		mPowerManagementValuesCharacteristic.battery = { raw_data, charger_plugged, charging, low_battery, full_battery in
			self.battery?(raw_data, charger_plugged, charging, low_battery, full_battery)
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var key: Data {
		set {
			mPowerManagementValuesCharacteristic.key	= newValue
		}
		get {
			return Data()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var seed: Data {
		set {
			mPowerManagementValuesCharacteristic.seed	= newValue
		}
		get {
			return Data()
		}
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
			log.e ("Unknown: \(characteristic.prettyID)")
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
			log.e ("Unknown: \(characteristic.prettyID)")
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
				log.e ("Unknown: \(characteristic.prettyID)")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID)")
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
		mPowerManagementValuesCharacteristic.didDisconnect()
	}

}
