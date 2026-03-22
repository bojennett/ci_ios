//
//  waCommonService.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 11/30/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class waCommonService: ci_obs_template {
	
	internal enum state {
		case idle
		case pair_start
		case pair_accountID
		case pair_verificationCode
		case pair_timeOffset
		case pair_randomNumber
		case pair_complete
		case measure_start
		case measure_verificationCode
		case measure_timeOffset
		case measure_measurement
		case measure_complete
	}
	
	var configuring: (()->())?
	var measuring: (()->())?
	var complete: (()->())?
	
	internal var mBPMeasurementChar			: waBloodPressureMeasurementCharacteristic?
	internal var mWeightMeasurementChar		: waWeightMeasurementCharacteristic?
	internal var mBatteryStatusChar			: waBatteryStatusCharacteristic?
	internal var mXferAppToDeviceChar		: waXferAppToDeviceCharacteristic?
	internal var mXferDeviceToAppChar		: waXferDeviceToAppCharacteristic?
	internal var mType						: CIDeviceType?
	internal var mState						: state

	internal let ACCOUNT_ID =  UInt32(0x08CAFE01)

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let uuid = waCommonDevice.characteristicUUID(rawValue: characteristic.prettyID()) {
			switch (uuid) {
			case .batteryStatus		: return true
			case .xferAppToDevice	: return true
			case .xferDeviceToApp	: return true
			case .weightMeasurement	: return true
			case .bpMeasurement		: return true
			}
		}
				
		return false
	}

	//--------------------------------------------------------------------------------
	//
	// Constructor
	//
	//--------------------------------------------------------------------------------
	init(_ type: CIDeviceType) {

		mState					= .idle
		mType					= type
		mBPMeasurementChar		= waBloodPressureMeasurementCharacteristic()
		mWeightMeasurementChar	= waWeightMeasurementCharacteristic()
		mBatteryStatusChar		= waBatteryStatusCharacteristic()
		mXferDeviceToAppChar	= waXferDeviceToAppCharacteristic()
		mXferAppToDeviceChar	= waXferAppToDeviceCharacteristic()

		super.init()

		mXferDeviceToAppChar?.passwordReceived = {
			switch (self.mState) {
			case .pair_start:
				self.mState			= .pair_accountID
				self.mXferAppToDeviceChar?.sendAccountID(self.ACCOUNT_ID)
			default:
				log.e ("Do not support getting a password in state \(self.mState)")
				self.complete?()
			}
		}
		
		mXferDeviceToAppChar?.randomNumberReceived = {
			switch (self.mState) {
			case .pair_randomNumber:
				self.configuring?()
				self.mState = .pair_timeOffset
				self.mXferAppToDeviceChar?.sendTimeOffset()
			case .measure_start:
				self.configuring?()
				self.mState = .measure_verificationCode
				self.mSendVerificationCode()
			default:
				log.e ("Do not know this state: \(self.mState)")
				self.complete?()
			}
		}
		
		mXferDeviceToAppChar?.unknownReceived = { command in
			log.e ("unknownReceived: \(String(format: "0x%02X", command))")
			self.complete?()
		}

		mXferDeviceToAppChar?.ackDisconnectReceived = {
			log.v ("ackDisconnectReceived")
			self.complete?()
		}
		
		mBPMeasurementChar?.measurementReceived = {
			log.v ("BP measurementReceived")
			if (self.mState == .measure_measurement) { self.mState = .measure_complete }
			else if (self.mState == .measure_complete) { self.mState = .measure_complete } // Just got another one
			else {
				log.e ("BP measurementReceived: Do not know what to do in state \(self.mState)")
			}
		}
		
		mWeightMeasurementChar?.measurementReceived = {
			log.v ("Weight measurementReceived")
			if (self.mState == .measure_measurement) { self.mState = .measure_complete }
			else if (self.mState == .measure_complete) { self.mState = .measure_complete } // Just got another one
			else {
				log.e ("Weight measurementReceived: Do not know what to do in state \(self.mState)")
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
	override func getMeasurements() -> [[ String : String ]] {
		switch (mType) {
		case .weightscale_welchallyn_rpmscale100:
			if let characteristic = mWeightMeasurementChar {
				return characteristic.getMeasurements()
			}
			else {
				return ([[ String : String ]]())
			}
		case .bpcuff_welchallyn_surebp:
			if let characteristic = mBPMeasurementChar {
				return characteristic.getMeasurements()
			}
			else {
				return ([[ String : String ]]())
			}
		default: return ([[ String : String ]]())
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getAttributes() -> [ String : String ] {
		switch (mType) {
		case .weightscale_welchallyn_rpmscale100:
			if let characteristic = mWeightMeasurementChar {
				return characteristic.getAttributes()
			}
			else {
				return ([ String : String ]())
			}
		case .bpcuff_welchallyn_surebp:
			if let characteristic = mBPMeasurementChar {
				return characteristic.getAttributes()
			}
			else {
				return ([ String : String ]())
			}
		default: return ([ String : String ]())
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setPassword(_ password: UInt32) {
		mXferDeviceToAppChar?.setPassword(password)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getPassword() -> UInt32 {
		if let characteristic = mXferDeviceToAppChar {
			return (characteristic.getPassword())
		}
		else {
			return (0)
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getErrorCode() -> CIErrorCode {
		switch (mState) {
		case .idle:						return(.initializationError)
		case .pair_start:				return(.initializationError)
		case .pair_accountID,
			 .pair_timeOffset,
			 .pair_randomNumber,
			 .pair_verificationCode:	return(.peripheralConfigError)
		case .pair_complete:			return(.none)
		case .measure_start:			return(.initializationError)
		case .measure_verificationCode,
			 .measure_timeOffset,
			 .measure_measurement:		return(.peripheralConfigError)
		case .measure_complete:			return(.none)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mSendVerificationCode() {
		if let appToDevice = mXferAppToDeviceChar, let deviceToApp = mXferDeviceToAppChar {
			appToDevice.sendVerificationCode(deviceToApp.getPassword() ^ deviceToApp.getRandomNumber())
		}
		else {
			log.e ("Characteristic doesn't exist")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ peripheral: CBPeripheral, pairing : Bool) {
		super.didConnect(peripheral, pairing: pairing)

		log.v ("")
		
		if (pairing) {
			mState = .pair_start
		}
		else {
			mState = .measure_start
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		mBPMeasurementChar?.didDisconnect()
		mWeightMeasurementChar?.didDisconnect()
		mBatteryStatusChar?.didDisconnect()
		mXferAppToDeviceChar?.didDisconnect()
		mXferDeviceToAppChar?.didDisconnect()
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
			if let uuid = waCommonDevice.characteristicUUID(rawValue: characteristic.prettyID()) {
				switch (uuid) {
				case .bpMeasurement		: mBPMeasurementChar?.didDiscover(peripheral, characteristic: characteristic)
				case .weightMeasurement	: mWeightMeasurementChar?.didDiscover(peripheral, characteristic: characteristic)
				case .batteryStatus		: mBatteryStatusChar?.didDiscover(peripheral, characteristic: characteristic)
				case .xferAppToDevice	: mXferAppToDeviceChar?.didDiscover(peripheral, characteristic: characteristic)
				case .xferDeviceToApp	: mXferDeviceToAppChar?.didDiscover(peripheral, characteristic: characteristic)
				}
			}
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if let uuid = waCommonDevice.characteristicUUID(rawValue: characteristic.prettyID()) {
			switch (uuid) {
			case .bpMeasurement		: mBPMeasurementChar?.didWriteValue()
			case .weightMeasurement	: mWeightMeasurementChar?.didWriteValue()
			case .xferAppToDevice	:
				mXferAppToDeviceChar?.didWriteValue()
				
				switch (mState) {
				case .pair_start	: break
				case .measure_start	: break
				case .pair_accountID: mState = .pair_randomNumber
				case .pair_timeOffset:
					mState	= .pair_verificationCode
					self.mSendVerificationCode()
				case .pair_verificationCode:
					mState = .pair_complete
					mXferAppToDeviceChar?.sendAckDisconnect()
				case .pair_complete	:
					self.complete?()
					break
				case .measure_verificationCode:
					mState			= .measure_timeOffset
					mXferAppToDeviceChar?.sendTimeOffset()
				case .measure_timeOffset:
					self.measuring?()
					mState			= .measure_measurement
				case .measure_measurement: break
				default:
					log.e("Don't know what to do in state \(mState)")
				}

			case .xferDeviceToApp	: mXferDeviceToAppChar?.didWriteValue()
			case .batteryStatus		: mBatteryStatusChar?.didWriteValue()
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		if let uuid = waCommonDevice.characteristicUUID(rawValue: characteristic.prettyID()) {
			switch (uuid) {
			case .bpMeasurement		: mBPMeasurementChar?.didUpdateNotificationState(characteristic.isNotifying)
			case .weightMeasurement	: mWeightMeasurementChar?.didUpdateNotificationState(characteristic.isNotifying)
			case .xferAppToDevice	: mXferAppToDeviceChar?.didUpdateNotificationState(characteristic.isNotifying)
			case .xferDeviceToApp	: mXferDeviceToAppChar?.didUpdateNotificationState(characteristic.isNotifying)
			case .batteryStatus		: mBatteryStatusChar?.didUpdateNotificationState(characteristic.isNotifying)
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
			if let uuid = waCommonDevice.characteristicUUID(rawValue: characteristic.prettyID()) {
				switch (uuid) {
				case .bpMeasurement		: mBPMeasurementChar?.didUpdateValue(value)
				case .weightMeasurement	: mWeightMeasurementChar?.didUpdateValue(value)
				case .xferAppToDevice	: mXferAppToDeviceChar?.didUpdateValue(value)
				case .xferDeviceToApp	: mXferDeviceToAppChar?.didUpdateValue(value)
				case .batteryStatus		: mBatteryStatusChar?.didUpdateValue(value)
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("No data: \(characteristic.prettyID())")
		}
	}

}
