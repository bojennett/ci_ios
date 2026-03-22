//
//  bcsdErrorEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdErrorEventsService: bcsd_serv_template {
	
	internal var mErrorEventRequestCharacteristic	: bcsdErrorEventRequestCharacteristic
	internal var mErrorEventCharacteristic			: bcsdErrorEventCharacteristic

	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mErrorEventCharacteristic.rawData)
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E380") }

	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdErrorEventRequestCharacteristic.uuid, bcsdErrorEventCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdErrorEventRequestCharacteristic.hit(characteristic)) { return true }
		if (bcsdErrorEventCharacteristic.hit(characteristic)) { return true }

		return false
	}

	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mErrorEventRequestCharacteristic	= bcsdErrorEventRequestCharacteristic()
		mErrorEventCharacteristic		 	= bcsdErrorEventCharacteristic()
		super.init()
		
		mErrorEventRequestCharacteristic.failed = { self.failed?() }
		
		mErrorEventCharacteristic.received = {
			self.currentDUID = self.currentDUID + 1
			DispatchQueue.main.async {
				self.mErrorEventRequestCharacteristic.getOne(self.currentDUID)
			}
		}

		mErrorEventCharacteristic.complete = { duid in
			if (duid != -1) { self.currentDUID = duid }
			self.complete?()
		}

	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[String : String]] {
		return (mErrorEventCharacteristic.getMeasurements())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func enableNotifications() {
		mErrorEventCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mErrorEventRequestCharacteristic.configured && mErrorEventCharacteristic.configured)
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
		case bcsdErrorEventRequestCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mErrorEventRequestCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			}
			else { log.e ("Peripheral is nil, cannot configure characteristic") }
			
		case bcsdErrorEventCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mErrorEventCharacteristic.didDiscover(peripheral, characteristic: characteristic)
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdErrorEventRequestCharacteristic.uuid: mErrorEventRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdErrorEventCharacteristic.uuid: mErrorEventCharacteristic.didUpdateValue(characteristic.value)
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
		case bcsdErrorEventRequestCharacteristic.uuid: mErrorEventRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdErrorEventCharacteristic.uuid: mErrorEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
	func getAll() {
		mErrorEventCharacteristic.setRunning()
		mErrorEventRequestCharacteristic.getFrom(currentDUID)
	}

}
