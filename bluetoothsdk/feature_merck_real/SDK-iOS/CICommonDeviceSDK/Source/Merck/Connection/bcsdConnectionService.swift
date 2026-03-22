//
//  bcsdConnectionService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class bcsdConnectionService: bcsd_serv_template {
	
	var getSeed: (()->())?
	
	internal var mRegistrationConfigured			: Bool = false
	
	internal var mConnectionStatusCharacteristic	: bcsdConnectionStatusCharacteristic!
	internal var mRegistrationCharacteristic		: bcsdRegistrationCharacteristic!
	
	//--------------------------------------------------------------------------------
	//
	// Time Info
	//
	//--------------------------------------------------------------------------------
	var rawTimeInfo: [ bcsdRawTimeDatum ] {
		return (mConnectionStatusCharacteristic.time_info)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Raw Data
	//
	//--------------------------------------------------------------------------------
	override var rawData: [ bcsdRawDatum ] {
		return (mConnectionStatusCharacteristic.rawData)
	}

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

		super.init()

		mConnectionStatusCharacteristic.allConfigured = { if (self.isConfigured()) { self.allConfigured?() } }
		
		mConnectionStatusCharacteristic.sendRegistration = {
			log.v ("mConnectionStatusCharacteristic: Pairing.  Need to send registration")
			self.mRegistrationCharacteristic?.sendRegistration()
		}
		
		mConnectionStatusCharacteristic.getSeed = {
			// If here, this means we were paired, so the registration characteristic is configured
			self.mRegistrationConfigured = true
			log.v ("mConnectionStatusCharacteristic: Not pairing.  Need to get seed")
			self.getSeed?()
		}
		
		mConnectionStatusCharacteristic.failed = { self.failed?() }
		
		mRegistrationCharacteristic.failed = { self.failed?() }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		return (mConnectionStatusCharacteristic.getAttributes())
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
			default: log.e ("Unknown: \(characteristic.prettyID())")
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
			case bcsdConnectionStatusCharacteristic.uuid	: mConnectionStatusCharacteristic.didUpdateValue(value)
			case bcsdRegistrationCharacteristic.uuid		: mRegistrationCharacteristic.didUpdateValue(value)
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
	var rtcID: Int { return mConnectionStatusCharacteristic.rtcID }
	var timeVerified: Bool { return mConnectionStatusCharacteristic.timeVerified }
}
