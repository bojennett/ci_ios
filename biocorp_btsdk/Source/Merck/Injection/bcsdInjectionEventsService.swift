//
//  bcsdInjectionEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdInjectionEventsService: bcsd_serv_template {
	
	internal enum state {
		case idle
		case discovered
		case armed
	}
	
	internal var mState									: state
	internal var mMissedAtLeastOne						: Bool
	internal var mHaveSentGetFromAlready				: Bool

	internal var mInjectionEventRequestCharacteristic	: bcsdInjectionEventRequestCharacteristic
	internal var mInjectionEventCharacteristic			: bcsdInjectionEventCharacteristic
	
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
		mInjectionEventRequestCharacteristic	= bcsdInjectionEventRequestCharacteristic()
		mInjectionEventCharacteristic 			= bcsdInjectionEventCharacteristic()
		mState									= .idle
		mMissedAtLeastOne						= false
		mHaveSentGetFromAlready					= false
		super.init()
		
		mInjectionEventRequestCharacteristic.failed = { self.failed?() }
		
		mInjectionEventCharacteristic.received = { advance in
			DispatchQueue.main.async {
				if (advance) {
					self.currentDUID 		= self.currentDUID + 1
					self.mMissedAtLeastOne	= false
				}
				else { self.mMissedAtLeastOne = true }
			}
		}
		
		mInjectionEventCharacteristic.complete = { raw_data in
			switch (self.mState) {
			case .idle			: log?.e ("complete: Received injections complete while idle (this is a bug!)")
			case .discovered	: log?.e ("complete: Received injections complete while discovered but not armed (this is a bug!)")
			case .armed			:
				log?.v ("complete: Received injections complete while running.  Send to application")
				self.complete?(raw_data)
				
				if (self.mMissedAtLeastOne) {
					log?.w ("complete: ... but didn't get all injections - missed at least one.  Get again from \(self.currentDUID)")
					DispatchQueue.main.async {
						self.getAll()
					}
				}
				else {
					log?.v ("complete: ... and got all injections")
				}
			}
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
	override var key: Data {
		set {
			mInjectionEventRequestCharacteristic.key	= newValue
			mInjectionEventCharacteristic.key			= newValue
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
			mInjectionEventRequestCharacteristic.seed	= newValue
			mInjectionEventCharacteristic.seed			= newValue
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
		mInjectionEventCharacteristic.enableNotifications()
		mState = .armed
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var discovered: Bool { return (mInjectionEventRequestCharacteristic.discovered && mInjectionEventCharacteristic.discovered) }
	override var configured: Bool { return (mInjectionEventRequestCharacteristic.configured && mInjectionEventCharacteristic.configured) }
	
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
			log.e ("Unknown: \(characteristic.prettyID)")
		}
		
		if (self.discovered) { mState = .discovered }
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
		case bcsdInjectionEventCharacteristic.uuid			: mInjectionEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
		case bcsdInjectionEventRequestCharacteristic.uuid	: mInjectionEventRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdInjectionEventCharacteristic.uuid			: mInjectionEventCharacteristic.didUpdateValue(characteristic.value)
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
	func getAll() {
		mInjectionEventCharacteristic.setExpectedDUID(currentDUID)
		mInjectionEventRequestCharacteristic.getFrom("Injections", currentDUID)
		//mInjectionEventRequestCharacteristic.getOne("Injections", currentDUID)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func waitEvent() {
		mInjectionEventCharacteristic.pRawData.removeAll()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mInjectionEventRequestCharacteristic.didDisconnect()
		mInjectionEventCharacteristic.didDisconnect()
		mState					= .idle
		mMissedAtLeastOne		= false
		mHaveSentGetFromAlready	= false
	}
}
