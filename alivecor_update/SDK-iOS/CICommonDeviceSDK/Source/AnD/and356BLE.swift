//
//  and356BLE.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/22/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class and356BLE: ci_device_template {
	internal enum state {
		case idle
		case pair_start
		case pair_configure
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_configure
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS						: obs_device_information?
	internal var mBAS						: obs_battery_service?
	internal var mWGT						: obs_weight_scale?
	internal var mCustom					: and356CustomService?
	internal var mState						: state
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID { return (org_bluetooth_service.device_information.UUID) }
	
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
				 org_bluetooth_service.weight_scale.UUID,
				 and356CustomService.scan_service ]
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckReady() {
		
		if let custom = mCustom, let wgt = mWGT, let bat = mBAS, let dis = mDIS {
			//log?.v ("Custom: \(custom.isConfigured()), WGT: \(wgt.isConfigured()), BAT: \(bat.isConfigured()), DIS: \(dis.isConfigured())")
			
			if (custom.isConfigured() && wgt.isConfigured() && bat.isConfigured() && dis.isConfigured()) {
				switch (mState) {
				case .pair_configure:
					mState = .pair_complete
					log.v ("Paired")
					self.oktoDisconnect?(false)
				case .measure_configure:
					mState = .measure_measure
					log.v ("Start measuring")
					self.progress?(.measuring)
					mCustom?.getAllData()
				case .measure_measure: break
				default:
					log.e ("Do not know what to do for checking ready while in state '\(mState)'")
				}
			}
		}
		else {
			log.e ("Missing Services!")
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
		mWGT		= obs_weight_scale()
		mCustom		= and356CustomService()
		mState		= .idle
		
		super.init()
		
		mCustom?.errorOccurred = { self.oktoDisconnect?(false) }
		mCustom?.allDone = { self.oktoDisconnect?(false) }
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
		case .pair_configure,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_configure,
			 .measure_measure,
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
		case .pair_configure,
			 .measure_configure:
			for characteristic in characteristics {
				if      obs_device_information.hit(characteristic) { mDIS?.didDiscoverCharacteristic(characteristic) }
				else if obs_battery_service.hit(characteristic) { mBAS?.didDiscoverCharacteristic(characteristic) }
				else if obs_weight_scale.hit(characteristic) { mWGT?.didDiscoverCharacteristic(characteristic) }
				else if and356CustomService.hit(characteristic) { mCustom?.didDiscoverCharacteristic(characteristic)}
				else {
					log.e ("Unknown: \(characteristic.prettyID())")
				}
			}
		default: log.e ("Do not know what to do in \(mState)")
		}
		
		mCheckReady()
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
		else if obs_weight_scale.hit(characteristic) { mWGT?.didUpdateNotificationState(characteristic) }
		else if and356CustomService.hit(characteristic) { mCustom?.didUpdateNotificationState(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
		
		mCheckReady()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if      obs_device_information.hit(characteristic) { mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didWriteValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWGT?.didWriteValue(characteristic) }
		else if and356CustomService.hit(characteristic) { mCustom?.didWriteValue(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
		
		mCheckReady()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		if      obs_device_information.hit(characteristic) { mDIS?.didUpdateValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWGT?.didUpdateValue(characteristic) }
		else if and356CustomService.hit(characteristic) { mCustom?.didUpdateValue(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.prettyID()): Do not know this characteristic")
		}
		
		mCheckReady()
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
		case .pair_start		:
			mState = .pair_configure
			self.progress?(.configuring)
			
		case .pair_configure	: return
		case .pair_cancelled	: return
			
		case .measure_start		:
			mState = .measure_configure
			self.progress?(.configuring)
			
		case .measure_configure	: return
		case .measure_cancelled	: return
		default:
			log.e ("didConnect: Nothing to report for status \(mState) on connection")
		}
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_configure))
		mBAS?.didConnect(peripheral, pairing: (mState == .pair_configure))
		mWGT?.didConnect(peripheral, pairing: (mState == .pair_configure))
		mCustom?.didConnect(peripheral, pairing: (mState == .pair_configure))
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
		mWGT?.didDisconnect()
		mCustom?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start,
			 .pair_configure:		self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]				= mBAS?.getAttributes()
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
			
		case .pair_cancelled:		self.pairingFailure?(.cancelled)
		case .measure_start,
			 .measure_configure:	self.measurementFailure?(.peripheralConfigError)
		case .measure_measure:
			if let bas = mBAS, let measurements = mCustom?.getMeasurements() {
				let resultStruct = measurementStruct(battery: bas.percentage, measurements: measurements)
				if let result = resultStruct.json { self.measurementSuccess?(result) }
				else { self.measurementFailure?(.noMeasurement) }
			}
			else { self.measurementFailure?(.noMeasurement) }
			
		case .measure_cancelled: self.measurementFailure?(.cancelled)
		}
		
		mState = state.idle
		self.progress?(.idle)

	}
}
