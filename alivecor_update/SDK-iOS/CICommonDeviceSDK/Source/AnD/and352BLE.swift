//
//  and352BLEV.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/1/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class and352BLE: ci_device_template {
	internal enum state {
		case idle
		case pair_start
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS						: obs_device_information?
	internal var mBAS						: obs_battery_service?
	internal var mWSS						: obs_weight_scale?
	internal var mState						: state
	
	internal var mDISConfigured				: Bool = false
	internal var mBATConfigured				: Bool = false
	internal var mWGTConfigured				: Bool = false

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID { return (org_bluetooth_service.weight_scale.UUID) }
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ org_bluetooth_service.device_information.UUID,
				 org_bluetooth_service.battery_service.UUID,
				 org_bluetooth_service.weight_scale.UUID ]
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckReady() {
		if (mWGTConfigured && mBATConfigured && mDISConfigured) {
			switch (mState) {
			case .pair_start:
				mState = .pair_complete
				log.v ("Paired")
				self.oktoDisconnect?(false)
			case .measure_start:
				mState = .measure_measure
				log.v ("Enable measurements")
				mWSS?.enableMeasurement()
			case .measure_measure: break
			default:
				log.e ("Do not know what to do for checking ready while in state '\(mState)'")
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
	override init() {
		mDIS		= obs_device_information()
		mBAS		= obs_battery_service()
		mWSS		= obs_weight_scale(hasDateTimeCharacteristic: true)
		mState		= .idle
		
		mBATConfigured	= false
		mDISConfigured 	= false
		mWGTConfigured	= false

		super.init()
		
		mDIS?.allConfigured = {
			log.v ("mDIS: allConfigured")
			self.mDISConfigured = true
			self.mCheckReady()
		}
		
		mBAS?.allConfigured = {
			log.v ("mBAT: allConfigured")
			self.mBATConfigured = true
			self.mCheckReady()
		}
		
		mWSS?.allConfigured = {
			log.v ("mWGT: allConfigured")
			self.mWGTConfigured = true
			self.mCheckReady()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		mState = .pair_start
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, indexes: String, uom: CIUoM) {
		super.measure(attributes, indexes: indexes, uom: uom)
		mState = .measure_start
		self.progress?(.searching)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func cancel() {
		log.v ("Cancel called: Current state is: \(mState)")

		switch (mState) {
		case .idle: break
		case .pair_start:
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_measure,
			 .measure_cancelled:
			mState = .measure_cancelled
			self.oktoDisconnect?(true)
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		switch mState {
		case .pair_start,
			 .measure_start:
			for characteristic in characteristics {
				if      obs_device_information.hit(characteristic) { mDIS?.didDiscoverCharacteristic(characteristic) }
				else if obs_battery_service.hit(characteristic) { mBAS?.didDiscoverCharacteristic(characteristic) }
				else if obs_weight_scale.hit(characteristic) { mWSS?.didDiscoverCharacteristic(characteristic) }
				else {
					log.e ("Unknown: \(characteristic.prettyID())")
				}
			}
		default: log.e ("Do not know what to do in \(mState)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic, error: Error?) {
		if      obs_device_information.hit(characteristic) { mDIS?.didUpdateNotificationState(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateNotificationState(characteristic) }
		else if obs_weight_scale.hit(characteristic) {
			
			// Got here because i enabled measurements
			switch (mState) {
			case .measure_start: mState = .measure_measure
			default: log.e ("Do not know what to do in \(mState)")
			}
			mWSS?.didUpdateNotificationState(characteristic)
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
		log.v ("\(characteristic.prettyID())")
		if      obs_device_information.hit(characteristic) { mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didWriteValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWSS?.didWriteValue(characteristic) }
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		switch (mState) {
		case .pair_start		: self.progress?(.configuring)
		case .pair_cancelled	: return
		case .measure_start		: self.progress?(.configuring)
		case .measure_cancelled	: return
		default:
			log.e ("didConnect: Nothing to report for status \(mState) on connection")
		}
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mBAS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mWSS?.didConnect(peripheral, pairing: (mState == .pair_start))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("")
		
		mBAS?.didDisconnect()
		mDIS?.didDisconnect()
		mWSS?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]				= mBAS?.getAttributes()
			pAttributes[CIAttributeKeys.weight_scale_service.rawValue]			= mWSS?.getAttributes()
			pAttributes[CIAttributeKeys.custom.rawValue]						= custom

			do {
				let jsonAttributes	= try JSONEncoder().encode(pAttributes)
				if let jsonAttributesString = String(data: jsonAttributes, encoding: .utf8) {
					self.pairingSuccess?(jsonAttributesString)
				}
				else {
					self.pairingFailure?(.peripheralTokenUnreadable)
				}
			}
			catch {
				self.pairingFailure?(.peripheralTokenUnreadable)
			}
			
		case .pair_cancelled:	self.pairingFailure?(.cancelled)
		case .measure_start:	self.measurementFailure?(.peripheralConfigError)
		case .measure_measure:
			if let bas = mBAS, let measurements = mWSS?.getMeasurements() {
				let resultStruct = measurementStruct(battery: bas.percentage, measurements: measurements)
				if let result = resultStruct.json { self.measurementSuccess?(result) }
				else { self.measurementFailure?(.noMeasurement) }
			}
			else { self.measurementFailure?(.noMeasurement) }
		case .measure_cancelled: self.measurementFailure?(.cancelled)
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
		let uuidString = characteristic.prettyID()
		
		if      obs_device_information.hit(characteristic) { mDIS?.didUpdateValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWSS?.didUpdateValue(characteristic) }
		else {
			log.e ("Unknown: \(uuidString): Do not know this characteristic")
		}
	}
}
