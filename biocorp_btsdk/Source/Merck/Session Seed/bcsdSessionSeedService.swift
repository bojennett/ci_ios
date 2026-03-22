//
//  bcsdSessionSeedService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdSessionSeedService: bcsd_serv_template {
	
	var receivedSeed: ((_ seed: Data)->())?
	
	internal var mSessionSeedCharacteristic	: bcsdSessionSeedCharacteristic!

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E310") }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdSessionSeedCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdSessionSeedCharacteristic.hit(characteristic)) { return true }

		return false
	}
	
	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mSessionSeedCharacteristic = bcsdSessionSeedCharacteristic()

		super.init()

		mSessionSeedCharacteristic.receivedSeed = { seed in self.receivedSeed?(seed) }
		mSessionSeedCharacteristic.failed = { self.failed?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mSessionSeedCharacteristic.configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Just discovering them all is enough.  We will not do OTA with this app
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdSessionSeedCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mSessionSeedCharacteristic.didDiscover(peripheral, characteristic: characteristic)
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			switch characteristic.uuid {
			case bcsdSessionSeedCharacteristic.uuid: mSessionSeedCharacteristic.didUpdateValue(value)
			default:
				log.e ("Unknown: \(characteristic.prettyID)")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID)")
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
		mSessionSeedCharacteristic?.read()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mSessionSeedCharacteristic.didDisconnect()
	}

}
