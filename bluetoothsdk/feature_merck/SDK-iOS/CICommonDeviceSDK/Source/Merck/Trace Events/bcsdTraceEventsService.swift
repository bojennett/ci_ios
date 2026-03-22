//
//  bcsdTraceEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdTraceEventsService: bcsd_serv_template {
	
	internal var mTraceEventRequestCharacteristic	: bcsdTraceEventRequestCharacteristic
	internal var mTraceEventCharacteristic			: bcsdTraceEventCharacteristic

	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mTraceEventCharacteristic.rawData)
	}

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E370") }

	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdTraceEventRequestCharacteristic.uuid, bcsdTraceEventCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdTraceEventRequestCharacteristic.hit(characteristic)) { return true }
		if (bcsdTraceEventCharacteristic.hit(characteristic)) { return true }

		return false
	}

	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mTraceEventRequestCharacteristic	= bcsdTraceEventRequestCharacteristic()
		mTraceEventCharacteristic 			= bcsdTraceEventCharacteristic()
		super.init()

		mTraceEventRequestCharacteristic.failed = { self.failed?() }
		
		mTraceEventCharacteristic.received = {
			self.currentDUID = self.currentDUID + 1
			DispatchQueue.main.async {
				self.mTraceEventRequestCharacteristic.getOne(self.currentDUID)
			}
		}

		mTraceEventCharacteristic.complete = { duid in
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
		return (mTraceEventCharacteristic.getMeasurements())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func enableNotifications() {
		mTraceEventCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mTraceEventRequestCharacteristic.configured && mTraceEventCharacteristic.configured)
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
		case bcsdTraceEventRequestCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mTraceEventRequestCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			}
			else { log.e ("Peripheral is nil, cannot configure characteristic") }
			
		case bcsdTraceEventCharacteristic.uuid:
			if let peripheral = pPeripheral {
				mTraceEventCharacteristic.didDiscover(peripheral, characteristic: characteristic)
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
		case bcsdTraceEventRequestCharacteristic.uuid: mTraceEventRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdTraceEventCharacteristic.uuid: mTraceEventCharacteristic.didUpdateValue(characteristic.value)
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
		case bcsdTraceEventRequestCharacteristic.uuid: mTraceEventRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdTraceEventCharacteristic.uuid: mTraceEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
		mTraceEventCharacteristic.setRunning()
		mTraceEventRequestCharacteristic.getFrom(currentDUID)
	}

}
