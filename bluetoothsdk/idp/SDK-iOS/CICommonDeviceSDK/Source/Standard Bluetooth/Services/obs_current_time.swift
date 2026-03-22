//
//  obs_current_time.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/9/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_current_time: ci_obs_template {
	internal var mCurrentTimeCharacteristic			: obc_current_time?
	internal var mReferenceTimeCharacteristic		: obc_reference_time_information?
	
	internal var mCurrentTimeConfigured				: Bool
	internal var mReferenceTimeConfigured			: Bool
	
	internal var mHasReferenceTime					: Bool
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.current_time.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
	
		uuids.append(org_bluetooth_characteristic.current_time.UUID)
		uuids.append(org_bluetooth_characteristic.reference_time_information.UUID)
		
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .current_time					: return true
			case .reference_time_information	: return true
			default								: return false
			}
		}
		
		return false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		if (mHasReferenceTime) {
			if ((mCurrentTimeConfigured == true) && (mReferenceTimeConfigured == true)) { return (true) }
		}
		else {
			if (mCurrentTimeConfigured == true) { return (true)}
		}
		
		return (false)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckReady() {
		if (mHasReferenceTime) {
			if ((mCurrentTimeConfigured == true) && (mReferenceTimeConfigured == true)) {
				self.allConfigured?()
			}
		}
		else {
			if (mCurrentTimeConfigured == true) { self.allConfigured?() }
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mCurrentTimeCharacteristic		= obc_current_time()
		mReferenceTimeCharacteristic	= obc_reference_time_information()
		
		mCurrentTimeConfigured			= false
		mReferenceTimeConfigured		= false
		mHasReferenceTime				= false
		
		super.init()
		
		mCurrentTimeCharacteristic?.allConfigured = {
			self.mCurrentTimeConfigured	= true
			self.mCheckReady()
		}
		
		mReferenceTimeCharacteristic?.allConfigured = {
			self.mReferenceTimeConfigured	= true
			self.mCheckReady()
		}
	}

	convenience init(hasReferenceTime: Bool) {
		self.init()
		mHasReferenceTime = hasReferenceTime
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .current_time					:
				if let peripheral = pPeripheral {
					mCurrentTimeCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				}
			case .reference_time_information	:
				if let peripheral = pPeripheral {
					mReferenceTimeCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				}
			default								:
				log.e ("Unknown: \(enumUUID)")
			}
		}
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .current_time					: mCurrentTimeCharacteristic?.didWriteValue()
			case .reference_time_information	: break
			default:
				log.e ("Unknown: \(enumUUID)")
			}
		}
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
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				switch (enumUUID) {
				case .current_time					: mCurrentTimeCharacteristic?.didUpdateValue(value)
				case .reference_time_information	: mReferenceTimeCharacteristic?.didUpdateValue(value)
				default								:
					log.e ("didUpdateValueFor: (UNKNOWN) \(enumUUID): Data = \(ciUtilities.hexStringFrom(value))")
				}
			}
			else {
				log.e ("didUpdateValueFor: (UNKNOWN) \(characteristic.uuid.uuidString.uppercased()): Data = \(ciUtilities.hexStringFrom(value))")
			}
		}
		else {
			log.e ("didUpdateValueFor: (UNKNOWN) \(characteristic.uuid.uuidString.uppercased())")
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
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .current_time					: mCurrentTimeCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			case .reference_time_information	: mReferenceTimeCharacteristic?.didUpdateNotificationState(characteristic.isNotifying)
			default:
				log.e ("Unknown: \(enumUUID)")
			}
		}
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
	
}
