//
//  bcsdTraceEventsService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class bcsdTraceEventsService: bcsd_serv_template {
	
	internal enum state {
		case idle
		case discovered
		case armed
	}
	
	internal var mState								: state
	internal var mMissedAtLeastOne					: Bool
	internal var mHaveSentGetFromAlready			: Bool
	
	internal var mTraceEventRequestCharacteristic	: bcsdTraceEventRequestCharacteristic
	internal var mTraceEventCharacteristic			: bcsdTraceEventCharacteristic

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
		mState								= .idle
		mMissedAtLeastOne					= false
		mHaveSentGetFromAlready				= false
		super.init()

		mTraceEventRequestCharacteristic.failed = { self.failed?() }
		
		mTraceEventCharacteristic.received = { advance in
			DispatchQueue.main.async {
				if (advance) {
					self.currentDUID 		= self.currentDUID + 1
					self.mMissedAtLeastOne	= false
				}
				else { self.mMissedAtLeastOne = true }
			}
		}

		mTraceEventCharacteristic.complete = { raw_data in
			switch (self.mState) {
			case .idle			: log?.e ("complete: Received traces complete while idle (this is a bug!)")
			case .discovered	: log?.e ("complete: Received traces complete while discovered but not armed (this is a bug!)")
			case .armed			:
				log?.v ("complete: Received traces complete while running.  Send to application")
				self.complete?(raw_data)
				
				if (self.mMissedAtLeastOne) {
					DispatchQueue.main.async {
						if (self.mHaveSentGetFromAlready) {
							log?.e ("complete: ... but didn't get all traces - missed at least one.  Have already had this happen once before.  So do nothing until next reconnect")
						}
						else {
							log?.w ("complete: ... but didn't get all traces - missed at least one.  Get again from '\(self.currentDUID)'")
							self.getAll()
							self.mHaveSentGetFromAlready	= true
						}
					}
				}
				else {
					log?.v ("complete: ... and got all traces")
				}
			}
		}
		
		mTraceEventCharacteristic.failed = { self.failed?() }
	}
	
	//--------------------------------------------------------------------------------
	// Variable Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var key: Data {
		set {
			mTraceEventRequestCharacteristic.key	= newValue
			mTraceEventCharacteristic.key			= newValue
		}
		get {
			return Data()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Variable Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var seed: Data {
		set {
			mTraceEventRequestCharacteristic.seed	= newValue
			mTraceEventCharacteristic.seed			= newValue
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
		mTraceEventCharacteristic.enableNotifications()
		mState = .armed
	}
	
	//--------------------------------------------------------------------------------
	// Variable Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override var discovered: Bool { return (mTraceEventRequestCharacteristic.discovered && mTraceEventCharacteristic.discovered) }
	override var configured: Bool { return (mTraceEventRequestCharacteristic.configured && mTraceEventCharacteristic.configured) }
	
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
		case bcsdTraceEventRequestCharacteristic.uuid: mTraceEventRequestCharacteristic.didUpdateValue(characteristic.value)
		case bcsdTraceEventCharacteristic.uuid: mTraceEventCharacteristic.didUpdateValue(characteristic.value)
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
		case bcsdTraceEventRequestCharacteristic.uuid: mTraceEventRequestCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
		case bcsdTraceEventCharacteristic.uuid: mTraceEventCharacteristic.didUpdateNotificationState(characteristic.isNotifying)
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
		mTraceEventCharacteristic.setExpectedDUID(currentDUID)
		mTraceEventRequestCharacteristic.getFrom("Traces", currentDUID)
		//mTraceEventRequestCharacteristic.getOne("Traces", currentDUID)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func waitEvent() {
		mTraceEventCharacteristic.pRawData.removeAll()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didDisconnect
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mTraceEventRequestCharacteristic.didDisconnect()
		mTraceEventCharacteristic.didDisconnect()
		mState					= .idle
		mMissedAtLeastOne		= false
		mHaveSentGetFromAlready	= false
	}
}
