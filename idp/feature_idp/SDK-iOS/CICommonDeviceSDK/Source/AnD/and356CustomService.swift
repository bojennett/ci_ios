//
//  and356BLECustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/22/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class and356CustomService: ci_obs_template {
	
	internal var mDataSettingChar		: and356DataSettingsCharacteristic?
	internal var mUserDataChar			: and356UserDataCharacteristic?
	internal var mCTChar				: obc_current_time?
	
	internal var mDataSettingEnabled	: Bool
	
	var errorOccurred: (()->())?
	var allDone: (()->())?

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == and356DataSettingsCharacteristic.uuid)			{ return true }
		if (characteristic.uuid == and356UserDataCharacteristic.uuid)				{ return true }
		if (characteristic.uuid == org_bluetooth_characteristic.current_time.UUID)	{ return true }

		return false
	}
	
	override class var scan_service		: CBUUID { return CBUUID(string: "cf1e9810-d4fc-0ba7-0a9e-cdaf76853000") }

	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (and356DataSettingsCharacteristic.uuid)
		uuids.append (and356UserDataCharacteristic.uuid)
		uuids.append (org_bluetooth_characteristic.current_time.UUID)
		return (uuids)
	}


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mDataSettingChar		= and356DataSettingsCharacteristic()
		mUserDataChar			= and356UserDataCharacteristic()
		mCTChar					= obc_current_time()

		mDataSettingEnabled	= false
		
		super.init()
		
		mDataSettingChar?.errorOccurred = { self.errorOccurred?() }
		mDataSettingChar?.allDone = { self.allDone?() }
		
		mUserDataChar?.haveReceivedData = { self.mDataSettingChar?.haveReceivedData() }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if let dataSetting = mDataSettingChar, let userData = mUserDataChar, let ct = mCTChar {
			return (dataSetting.isConfigured() && userData.isConfigured() && ct.isConfigured())
		}
		else {
			return (false)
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
		if let userData = mUserDataChar { return (userData.getMeasurements()) }
		else { return ([[ String : String ]]()) }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Only enable the notifications (measurments) when not pairing.  Only enable
	// reading of attributes when pairing
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let peripheral = pPeripheral {
			if (characteristic.uuid == and356DataSettingsCharacteristic.uuid)				{ mDataSettingChar?.didDiscover(peripheral, characteristic: characteristic) }
			else if (characteristic.uuid == and356UserDataCharacteristic.uuid)				{ mUserDataChar?.didDiscover(peripheral, characteristic: characteristic) }
			else if (characteristic.uuid == org_bluetooth_characteristic.current_time.UUID)	{ mCTChar?.didDiscover(peripheral, characteristic: characteristic) }
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No peripheral for \(characteristic.prettyID())")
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
		if (characteristic.uuid == and356DataSettingsCharacteristic.uuid)				{
			mDataSettingChar?.didUpdateNotificationState(characteristic.isNotifying)
			mDataSettingEnabled	= true
		}
		else if (characteristic.uuid == and356UserDataCharacteristic.uuid)				{ mUserDataChar?.didUpdateNotificationState(characteristic.isNotifying) }
		else if (characteristic.uuid == org_bluetooth_characteristic.current_time.UUID)	{ mCTChar?.didUpdateNotificationState(characteristic.isNotifying) }
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
		
		// When i've updated all the notification states (which means current time and user data are fully configured, I can do stuff
		//    * When pairing, i'm going to erase data (which will fully configure the device for disconnection
		//    * When measuring, I can say the data settings are fully configured so a measurement can be started
		if let userData = mUserDataChar, let ct = mCTChar {
			if (mDataSettingEnabled && userData.isConfigured() && ct.isConfigured()) {
				if (pPairing) { mDataSettingChar?.erase() }
				else {
					mDataSettingChar?.mConfigured = true
				}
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			if      (characteristic.uuid == and356DataSettingsCharacteristic.uuid)			{ mDataSettingChar?.didUpdateValue(value) }
			else if (characteristic.uuid == and356UserDataCharacteristic.uuid)				{ mUserDataChar?.didUpdateValue(value) }
			else if (characteristic.uuid == org_bluetooth_characteristic.current_time.UUID)	{ mCTChar?.didUpdateValue(value) }
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data: \(characteristic.prettyID())")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if      (characteristic.uuid == and356DataSettingsCharacteristic.uuid)			{ mDataSettingChar?.didWriteValue() }
		else if (characteristic.uuid == and356UserDataCharacteristic.uuid)				{ mUserDataChar?.didWriteValue() }
		else if (characteristic.uuid == org_bluetooth_characteristic.current_time.UUID)	{ mCTChar?.didWriteValue() }
		else {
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
	func getAllData() {
		mDataSettingChar?.getAllData()
	}
}
