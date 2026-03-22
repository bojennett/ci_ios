//
//  bcsdTimeService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/27/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdTimeService: bcsd_serv_template {
	
	internal var mTimeDeviceTimeRequestCharacteristic	: bcsdTimeDeviceTimeRequestCharacteristic
	internal var mTimeCurrentDeviceTimeCharacteristic	: bcsdTimeCurrentDeviceTimeCharacteristic
	internal var mTimeTimeServiceRequestCharacteristic	: bcsdTimeTimeServiceRequestCharacteristic

	var offset: Int {
		set {
			mTimeDeviceTimeRequestCharacteristic.offset	= newValue
		}
		get {
			return mTimeDeviceTimeRequestCharacteristic.offset
		}
	}
	
	var receivedOffset: ((_ offset: Int)->())?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E3B0") }

	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdTimeDeviceTimeRequestCharacteristic.uuid, bcsdTimeCurrentDeviceTimeCharacteristic.uuid, bcsdTimeTimeServiceRequestCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdTimeDeviceTimeRequestCharacteristic.hit(characteristic)) { return true }
		if (bcsdTimeCurrentDeviceTimeCharacteristic.hit(characteristic)) { return true }
		if (bcsdTimeTimeServiceRequestCharacteristic.hit(characteristic)) { return true }

		return false
	}

	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mTimeDeviceTimeRequestCharacteristic	= bcsdTimeDeviceTimeRequestCharacteristic()
		mTimeCurrentDeviceTimeCharacteristic	= bcsdTimeCurrentDeviceTimeCharacteristic()
		mTimeTimeServiceRequestCharacteristic	= bcsdTimeTimeServiceRequestCharacteristic()
		
		super.init()
		
		mTimeTimeServiceRequestCharacteristic.time_request = {
			DispatchQueue.main.async {
				self.mTimeDeviceTimeRequestCharacteristic.unlock()
			}
		}
		
		mTimeCurrentDeviceTimeCharacteristic.receivedOffset = { offset in
			DispatchQueue.main.async {
				self.mTimeDeviceTimeRequestCharacteristic.offset = offset
				self.receivedOffset?(offset)
			}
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
			mTimeDeviceTimeRequestCharacteristic.key	= newValue
			mTimeCurrentDeviceTimeCharacteristic.key	= newValue
			mTimeTimeServiceRequestCharacteristic.key	= newValue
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
			mTimeDeviceTimeRequestCharacteristic.seed	= newValue
			mTimeCurrentDeviceTimeCharacteristic.seed	= newValue
			mTimeTimeServiceRequestCharacteristic.seed	= newValue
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
		mTimeCurrentDeviceTimeCharacteristic.enableNotifications()
		mTimeTimeServiceRequestCharacteristic.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mTimeDeviceTimeRequestCharacteristic.configured &&
				mTimeCurrentDeviceTimeCharacteristic.configured &&
				mTimeTimeServiceRequestCharacteristic.configured)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ peripheral: CBPeripheral, pairing: Bool) {
		super.didConnect(peripheral, pairing: pairing)
		
		mTimeDeviceTimeRequestCharacteristic.didConnect(pairing)
		mTimeCurrentDeviceTimeCharacteristic.didConnect(pairing)
		mTimeTimeServiceRequestCharacteristic.didConnect(pairing)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let peripheral = pPeripheral {
			switch characteristic.uuid {
			case bcsdTimeDeviceTimeRequestCharacteristic.uuid: mTimeDeviceTimeRequestCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			case bcsdTimeCurrentDeviceTimeCharacteristic.uuid: mTimeCurrentDeviceTimeCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			case bcsdTimeTimeServiceRequestCharacteristic.uuid: mTimeTimeServiceRequestCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			default:
				log.e ("Unknown: \(characteristic.prettyID)")
			}
		}
		else { log.e ("Peripheral is nil, cannot configure characteristic") }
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
		case bcsdTimeDeviceTimeRequestCharacteristic.uuid: mTimeDeviceTimeRequestCharacteristic.didWriteValue()
		case bcsdTimeCurrentDeviceTimeCharacteristic.uuid: mTimeCurrentDeviceTimeCharacteristic.didWriteValue()
		case bcsdTimeTimeServiceRequestCharacteristic.uuid: mTimeTimeServiceRequestCharacteristic.didWriteValue()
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
		switch characteristic.uuid {
		case bcsdTimeDeviceTimeRequestCharacteristic.uuid: mTimeDeviceTimeRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdTimeCurrentDeviceTimeCharacteristic.uuid: mTimeCurrentDeviceTimeCharacteristic.didUpdateValue(characteristic.value)
		case bcsdTimeTimeServiceRequestCharacteristic.uuid: mTimeTimeServiceRequestCharacteristic.didUpdateValue(characteristic.value)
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
		case bcsdTimeDeviceTimeRequestCharacteristic.uuid: mTimeDeviceTimeRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdTimeCurrentDeviceTimeCharacteristic.uuid: mTimeCurrentDeviceTimeCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdTimeTimeServiceRequestCharacteristic.uuid: mTimeTimeServiceRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		default:
			log.e ("Unknown: \(characteristic.prettyID)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Device Time Request functions
	//
	//--------------------------------------------------------------------------------
	func setTime() {
		mTimeDeviceTimeRequestCharacteristic.setTime()
	}
	
	func unlock() {
		mTimeDeviceTimeRequestCharacteristic.unlock()
	}
	
	var haveOffset: Bool { return mTimeCurrentDeviceTimeCharacteristic.haveOffset }
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mTimeDeviceTimeRequestCharacteristic.didDisconnect()
		mTimeCurrentDeviceTimeCharacteristic.didDisconnect()
		mTimeTimeServiceRequestCharacteristic.didDisconnect()
	}
}
