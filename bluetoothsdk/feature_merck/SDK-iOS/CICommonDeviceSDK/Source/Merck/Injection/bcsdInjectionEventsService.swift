//
//  bcsdInjectionEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdInjectionEventsService: bcsd_serv_template {
	
	internal var mInjectionEventRequestCharacteristic	: bcsdInjectionEventRequestCharacteristic
	internal var mInjectionEventCharacteristic			: bcsdInjectionEventCharacteristic
	
	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mInjectionEventCharacteristic.rawData)
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E360") }

	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdInjectionEventRequestCharacteristic.uuid, bcsdInjectionEventCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdInjectionEventRequestCharacteristic.hit(characteristic)) { return true }
		if (bcsdInjectionEventCharacteristic.hit(characteristic)) { return true }

		return false
	}

	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mInjectionEventRequestCharacteristic = bcsdInjectionEventRequestCharacteristic()
		mInjectionEventCharacteristic 	= bcsdInjectionEventCharacteristic()
		super.init()
		
		mInjectionEventRequestCharacteristic.failed = { self.failed?() }
		
		mInjectionEventCharacteristic.received = {
			self.currentDUID = self.currentDUID + 1
			DispatchQueue.main.async {
				self.mInjectionEventRequestCharacteristic.getOne(self.currentDUID)
			}
		}
		
		mInjectionEventCharacteristic.complete = { duid in
			if (duid != -1) { self.currentDUID = duid }
			self.complete?()
		}

		mInjectionEventCharacteristic.failed = { self.failed?() }
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func enableNotifications() {
		mInjectionEventCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mInjectionEventRequestCharacteristic.configured && mInjectionEventCharacteristic.configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[String : String]] {
		return (mInjectionEventCharacteristic.getMeasurements())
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
		case bcsdInjectionEventRequestCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mInjectionEventRequestCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			}
			else { log.e ("Peripheral is nil, cannot configure characteristic") }
			
		case bcsdInjectionEventCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mInjectionEventCharacteristic.didDiscover(peripheral, characteristic: characteristic)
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
		case bcsdInjectionEventRequestCharacteristic.uuid	: mInjectionEventRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdInjectionEventCharacteristic.uuid	: mInjectionEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
			case bcsdInjectionEventRequestCharacteristic.uuid	: mInjectionEventRequestCharacteristic.didUpdateValue(value)
			case bcsdInjectionEventCharacteristic.uuid	: mInjectionEventCharacteristic.didUpdateValue(value)
			default:
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data for \(characteristic.prettyID())")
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
		mInjectionEventCharacteristic.setRunning()
		mInjectionEventRequestCharacteristic.getFrom(currentDUID)
	}

}
