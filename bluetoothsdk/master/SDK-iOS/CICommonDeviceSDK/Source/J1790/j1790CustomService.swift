//
//  j1790CustomService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class j1790CustomService: ci_obs_template {
	var measurementReceived: (()->())?
	var configured: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return CBUUID(string: "FFF0".uppercased()) }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (j1790TxCharacteristic.uuid)
		uuids.append (j1790RxCharacteristic.uuid)
		
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if (characteristic.uuid == j1790TxCharacteristic.uuid) { return (true) }
		if (characteristic.uuid == j1790RxCharacteristic.uuid) { return (true) }

		return (false)
	}
	
	internal var mTxCharacteristic	: j1790TxCharacteristic?
	internal var mRxCharacteristic	: j1790RxCharacteristic?
	
	internal var mConfigured		: Bool
	internal var mConfigureFailed	: Bool
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mTxCharacteristic	= j1790TxCharacteristic()
		mRxCharacteristic	= j1790RxCharacteristic()
		mConfigured			= false
		mConfigureFailed	= false

		super.init()
		
		mRxCharacteristic?.receivedSetTime = { isOK in
			if (isOK) {
				if (self.pPairing) {
					self.mTxCharacteristic?.readBattery()
				}
				else {
					self.mConfigured		= true
					self.mConfigureFailed	= false
					self.configured?()
				}
			}
			else {
				self.mConfigured		= true
				self.mConfigureFailed	= true
			}
		}

		mRxCharacteristic?.receivedBattery = { isOK in
			if (isOK) { self.mTxCharacteristic?.readMacAddress() }
			else {
				self.mConfigured		= true
				self.mConfigureFailed	= true
			}
		}
		
		mRxCharacteristic?.receivedMacAddress = { isOK in
			if (isOK) { self.mTxCharacteristic?.readSoftwareVersionNumber() }
			else {
				self.mConfigured		= true
				self.mConfigureFailed	= true
			}
		}
		
		mRxCharacteristic?.receivedSoftwareVersionNumber	= { isOK in
			if (isOK) { self.mTxCharacteristic?.sendMotorVibration() }
			else {
				self.mConfigured		= true
				self.mConfigureFailed	= true
			}
		}
		
		mRxCharacteristic?.receivedSendMotorVibration	= { isOK in
			self.mConfigured = true
			if (isOK == false) {
				self.mConfigureFailed	= true
			}
			
			self.configured?()
		}
		
		mRxCharacteristic?.receivedGetTotalStepsData	= {
			self.measurementReceived?()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool { return mConfigured }
	func configureFailed() -> Bool { return mConfigureFailed }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure() {
		self.mTxCharacteristic?.getTotalSteps()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [String : String] {
		if let characteristic = mRxCharacteristic { return (characteristic.getAttributes()) }
		return ([ String : String ]())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getMeasurements() -> [[ String : String ]] {
		if let characteristic = mRxCharacteristic { return (characteristic.getMeasurements()) }
		return ([[ String : String]]())
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mConfigure() {
		mTxCharacteristic?.setTime()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if (characteristic.uuid == j1790TxCharacteristic.uuid) {
			log.v ("didDiscoverCharacteristic: \(characteristic.uuid)")
			if let peripheral = pPeripheral {
				mTxCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				
				if let rx = mRxCharacteristic {
					if (rx.isDiscovered()) { mConfigure() }
				}
			}
			else {
				log.e ("The peripheral doesn't exist - not discovering the characteristic")
			}
		}
		else if (characteristic.uuid == j1790RxCharacteristic.uuid) {
			log.v ("didDiscoverCharacteristic: \(characteristic.uuid)")
			if let peripheral = pPeripheral {
				mRxCharacteristic?.didDiscover(peripheral, characteristic: characteristic)
				mRxCharacteristic?.enableNotifications()
				
				if let tx = mTxCharacteristic {
					if (tx.isDiscovered()) { mConfigure() }
				}
			}
			else {
				log.e ("The peripheral doesn't exist - not discovering the characteristic")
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
		if      (characteristic.uuid == j1790TxCharacteristic.uuid) { mTxCharacteristic?.didWriteValue() }
		else if (characteristic.uuid == j1790RxCharacteristic.uuid) { mRxCharacteristic?.didWriteValue() }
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
			if      (characteristic.uuid == j1790TxCharacteristic.uuid) { mTxCharacteristic?.didUpdateValue(value) }
			else if (characteristic.uuid == j1790RxCharacteristic.uuid) { mRxCharacteristic?.didUpdateValue(value)}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.v ("\(characteristic.prettyID()): No data")
		}
	}
	
}
