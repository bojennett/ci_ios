//
//  bcsdConnectionService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdConnectionService: bcsd_serv_template {
	
	var getSeed: (()->())?
	var generateKey: (()->())?
	var time_info: ((_ info: bcsdRawTimeDatum)->())?
	
	var haveOffset: Bool
	
	var lostPower: Bool {
		return mConnectionStatusCharacteristic.lostPower
	}
	
	var offset: Int {
		set {
			mConnectionStatusCharacteristic.offset	= newValue
			haveOffset								= true
		}
		get {
			return mConnectionStatusCharacteristic.offset
		}
	}
	
	var rtc_id: Int {
		set {
			mConnectionStatusCharacteristic.rtc_id	= newValue
		}
		get {
			return mConnectionStatusCharacteristic.rtc_id
		}
	}

	var rID: Int {
		set {
			mConnectionStatusCharacteristic.rID = newValue
		}
		get {
			return mConnectionStatusCharacteristic.rID
		}
	}
	
	override var key: Data {
		set {
			log.e ("Cannot assign key to this service!")
		}
		get {
			return mRegistrationCharacteristic.key
		}
	}
	
	internal var mRegistrationConfigured			: Bool = false
	
	internal var mConnectionStatusCharacteristic	: bcsdConnectionStatusCharacteristic
	internal var mRegistrationCharacteristic		: bcsdRegistrationCharacteristic
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "E300") }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		return ([ bcsdConnectionStatusCharacteristic.uuid, bcsdRegistrationCharacteristic.uuid ])
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (bcsdConnectionStatusCharacteristic.hit(characteristic)) { return true }
		if (bcsdRegistrationCharacteristic.hit(characteristic)) { return true }
		
		return false
	}
	
	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	override init() {
		mConnectionStatusCharacteristic = bcsdConnectionStatusCharacteristic()
		mRegistrationCharacteristic 	= bcsdRegistrationCharacteristic()
		haveOffset						= false

		super.init()
		
		mConnectionStatusCharacteristic.sendRegistration = {
			log.v ("mConnectionStatusCharacteristic: Pairing.  Need to send registration")
			self.generateKey?()
		}
		
		mConnectionStatusCharacteristic.getSeed = {
			// If here, this means we were paired, so the registration characteristic is configured
			self.mRegistrationConfigured = true
			log.v ("mConnectionStatusCharacteristic: Not pairing.  Need to get seed")
			self.getSeed?()
		}
		
		mConnectionStatusCharacteristic.time_info = { info in
			self.time_info?(info)
		}
		
		mConnectionStatusCharacteristic.failed = { self.failed?() }
		
		mConnectionStatusCharacteristic.complete = { raw_data in self.complete?(raw_data) }
		
		mRegistrationCharacteristic.failed = { self.failed?() }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func sendRegistration(_ key: Data) {
		self.mRegistrationCharacteristic.sendRegistration(key)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: sendTimeInfo()
	//--------------------------------------------------------------------------------
	//
	// This will send a time info package to the app from a higher level call
	//
	//--------------------------------------------------------------------------------
	func sendTimeInfo() {
		self.mConnectionStatusCharacteristic.sendTimeInfo()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var configured: Bool {
		return (mConnectionStatusCharacteristic.configured && mRegistrationConfigured)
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
		
		haveOffset	= false
		mConnectionStatusCharacteristic.didConnect(pairing)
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
			case bcsdConnectionStatusCharacteristic.uuid	: mConnectionStatusCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			case bcsdRegistrationCharacteristic.uuid	 	: mRegistrationCharacteristic.didDiscover(peripheral, characteristic: characteristic)
			default: log.e ("Unknown: \(characteristic.prettyID)")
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdConnectionStatusCharacteristic.uuid	: mConnectionStatusCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdRegistrationCharacteristic.uuid		: mRegistrationCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
			case bcsdConnectionStatusCharacteristic.uuid	: mConnectionStatusCharacteristic.didUpdateValue(value)
			case bcsdRegistrationCharacteristic.uuid		: mRegistrationCharacteristic.didUpdateValue(value)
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
	var timeVerified: Bool { return mConnectionStatusCharacteristic.timeVerified }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mConnectionStatusCharacteristic.didDisconnect()
		mRegistrationCharacteristic.didDisconnect()
		haveOffset	= false
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func waitEvent() {
		mConnectionStatusCharacteristic.pRawData.removeAll()
	}
}
