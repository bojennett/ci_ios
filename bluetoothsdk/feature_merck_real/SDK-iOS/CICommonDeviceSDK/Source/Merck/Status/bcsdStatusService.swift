//
//  bcsdStatusService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/7/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class bcsdStatusService: bcsd_serv_template {
	
	internal var mEasyLogStatusCharacteristic	: bcsdStatusEasyLogCharacteristic!

	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mEasyLogStatusCharacteristic.rawData)
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E3A0") }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdStatusEasyLogCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdStatusEasyLogCharacteristic.hit(characteristic)) { return true }
		
		return false
	}
	
	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mEasyLogStatusCharacteristic = bcsdStatusEasyLogCharacteristic()

		super.init()
		
		mEasyLogStatusCharacteristic.failed = { self.failed?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		return (mEasyLogStatusCharacteristic.getAttributes())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func enableNotifications() {
		mEasyLogStatusCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mEasyLogStatusCharacteristic.configured)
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
		case bcsdStatusEasyLogCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mEasyLogStatusCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			}
			else { log.e ("Peripheral is nil, cannot configure characteristic") }
						
		default: log.e ("Unknown: \(characteristic.prettyID())")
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
		case bcsdStatusEasyLogCharacteristic.uuid	: mEasyLogStatusCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
			case bcsdStatusEasyLogCharacteristic.uuid	: mEasyLogStatusCharacteristic.didUpdateValue(value)
			default:
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID())")
		}
	}
}
