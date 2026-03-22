//
//  bcsdErrorEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdErrorEventsService: bcsd_serv_template {
	
	internal enum state {
		case idle
		case discovered
		case armed
	}
	
	internal var mState								: state
	internal var mMissedAtLeastOne					: Bool
	internal var mHaveSentGetFromAlready			: Bool

	internal var mErrorEventRequestCharacteristic	: bcsdErrorEventRequestCharacteristic
	internal var mErrorEventCharacteristic			: bcsdErrorEventCharacteristic

	var error: ((_ timeStamp: Int, _ eventCode: Int)->())?
	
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
		mState								= .idle
		mMissedAtLeastOne					= false
		mHaveSentGetFromAlready				= false
		super.init()
		
		mErrorEventRequestCharacteristic.failed = { self.failed?() }
		
		mErrorEventCharacteristic.error		= { timestamp, eventCode in self.error?(timestamp, eventCode)}
		
		mErrorEventCharacteristic.received = { advance in
			DispatchQueue.main.async {
				if (advance) {
					self.currentDUID 		= self.currentDUID + 1
					self.mMissedAtLeastOne	= false
				}
				else { self.mMissedAtLeastOne = true }
			}
		}

		mErrorEventCharacteristic.complete = { raw_data in
			switch (self.mState) {
			case .idle			: log?.e ("complete: Received errors complete while idle (this is a bug!)")
			case .discovered	: log?.e ("complete: Received errors complete while discovered but not armed (this is a bug!)")
			case .armed			:
				log?.v ("complete: Received errors complete while running.  Send to application")
				self.complete?(raw_data)
				
				if (self.mMissedAtLeastOne) {
					log?.w ("complete: ... but didn't get all errors - missed at least one.  Get again from \(self.currentDUID)")
					DispatchQueue.main.async {
						self.getAll()
					}
				}
				else {
					log?.v ("complete: ... and got all errors")
				}
			}
		}
		
		mErrorEventCharacteristic.failed = { self.failed?() }		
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
			mErrorEventRequestCharacteristic.key	= newValue
			mErrorEventCharacteristic.key			= newValue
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
			mErrorEventRequestCharacteristic.seed	= newValue
			mErrorEventCharacteristic.seed			= newValue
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
		mErrorEventCharacteristic.enableNotifications()
		mState = .armed
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var discovered: Bool { return (mErrorEventRequestCharacteristic.discovered && mErrorEventCharacteristic.discovered) }
	override var configured: Bool { return (mErrorEventRequestCharacteristic.configured && mErrorEventCharacteristic.configured) }
	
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		switch characteristic.uuid {
		case bcsdErrorEventRequestCharacteristic.uuid: mErrorEventRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdErrorEventCharacteristic.uuid: mErrorEventCharacteristic.didUpdateValue(characteristic.value)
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
		case bcsdErrorEventRequestCharacteristic.uuid: mErrorEventRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdErrorEventCharacteristic.uuid: mErrorEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
		mErrorEventCharacteristic.setExpectedDUID(currentDUID)
		mErrorEventRequestCharacteristic.getFrom("Errors", currentDUID)
		//mErrorEventRequestCharacteristic.getOne("Errors", currentDUID)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func waitEvent() {
		mErrorEventCharacteristic.pRawData.removeAll()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mErrorEventRequestCharacteristic.didDisconnect()
		mErrorEventCharacteristic.didDisconnect()
		mState					= .idle
		mMissedAtLeastOne		= false
		mHaveSentGetFromAlready	= false
	}
}
