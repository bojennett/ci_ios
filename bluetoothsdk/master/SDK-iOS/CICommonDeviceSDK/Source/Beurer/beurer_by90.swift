//
//  by90.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 2/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class beurer_by90: CICommonDevice {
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
	internal var mBAT						: obs_battery_service?
	internal var mWGT						: obs_weight_scale?
	internal var mCTS						: obs_current_time?
	internal var mState						: state
	
	internal var mDISConfigured				: Bool = false
	internal var mBATConfigured				: Bool = false
	internal var mWGTConfigured				: Bool = false
	internal var mCTSConfigured				: Bool = false

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return (org_bluetooth_service.weight_scale.UUID)
	}
	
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
				 org_bluetooth_service.current_time.UUID ]
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func getCharacteristicUUIDsFor(_ service: String) -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		switch (service.uppercased()) {
		case org_bluetooth_service.device_information.rawValue	: uuids.append(contentsOf: obs_device_information.discover_characteristics())
		case org_bluetooth_service.battery_service.rawValue		: uuids.append(contentsOf: obs_battery_service.discover_characteristics())
		case org_bluetooth_service.weight_scale.rawValue		: uuids.append(contentsOf: obs_weight_scale.discover_characteristics())
		case org_bluetooth_service.current_time.rawValue		: uuids.append(contentsOf: obs_current_time.discover_characteristics())
		default: break
		}
				
		return (uuids)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCheckReady() {
		log.v ("\(mState): WGT: \(mWGTConfigured), BAT: \(mBATConfigured), DIS: \(mDISConfigured), CTS: \(mCTSConfigured)")
		if (mWGTConfigured && mBATConfigured && mDISConfigured && mCTSConfigured) {
			switch (mState) {
			case .pair_start:
				mState = .pair_complete
				log.v ("Paired")
				self.oktoDisconnect?(false)
			case .measure_start:
				mState = .measure_measure
				log.v ("Enable measurements")
				self.progress?(.measuring)
				mWGT?.enableMeasurement()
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
		mBAT		= obs_battery_service()
		mWGT		= obs_weight_scale()
		mCTS		= obs_current_time(hasReferenceTime: false)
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
		
		mBAT?.allConfigured = {
			log.v ("mBAT: allConfigured")
			self.mBATConfigured = true
			self.mCheckReady()
		}
		
		mWGT?.allConfigured = {
			log.v ("mWGT: allConfigured")
			self.mWGTConfigured = true
			self.mCheckReady()
		}
		
		mCTS?.allConfigured = {
			log.v ("mCTS: allConfigured")
			self.mCTSConfigured = true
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
	override func measure(_ attributes: String, uom: CIUoM) {
		super.measure(attributes, uom: uom)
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
				else if obs_battery_service.hit(characteristic) { mBAT?.didDiscoverCharacteristic(characteristic) }
				else if obs_weight_scale.hit(characteristic) { mWGT?.didDiscoverCharacteristic(characteristic) }
				else if obs_current_time.hit(characteristic) { mCTS?.didDiscoverCharacteristic(characteristic) }
				else {
					log.e ("Unknown: \(characteristic.uuid.uuidString.uppercased())")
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
		else if obs_battery_service.hit(characteristic) { mBAT?.didUpdateNotificationState(characteristic) }
		else if obs_weight_scale.hit(characteristic) {
			
			// Got here because i enabled measurements
			switch (mState) {
			case .measure_start: mState = .measure_measure
			default: break
			}
			mWGT?.didUpdateNotificationState(characteristic)
		}
		else if obs_current_time.hit(characteristic) { mCTS?.didUpdateNotificationState(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.uuid.uuidString.uppercased())")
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
		log.v ("\(characteristic.uuid.uuidString.uppercased())")
		if      obs_device_information.hit(characteristic) { mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAT?.didWriteValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWGT?.didWriteValue(characteristic) }
		else if obs_current_time.hit(characteristic) { mCTS?.didWriteValue(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.uuid.uuidString.uppercased())")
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
		
		if (mState == .pair_cancelled) { return }
		if (mState == .measure_cancelled) { return }

		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mBAT?.didConnect(peripheral, pairing: (mState == .pair_start))
		mWGT?.didConnect(peripheral, pairing: (mState == .pair_start))
		mCTS?.didConnect(peripheral, pairing: (mState == .pair_start))

		switch (mState) {
		case .pair_start:		self.progress?(.connecting)
		case .measure_start:	self.progress?(.connecting)
		default:
			log.e ("didConnect: Nothing to report for status \(mState) on connection")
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
		super.didDisconnect()
		log.v ("")
		
		mBAT?.didDisconnect()
		mDIS?.didDisconnect()
		mWGT?.didDisconnect()
		mCTS?.didDisconnect()

		switch (mState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]				= mBAT?.getAttributes()
			pAttributes[CIAttributeKeys.weight_scale_service.rawValue]			= mWGT?.getAttributes()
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
			let wgt_measurements	= mWGT?.getMeasurements()
			
			if let measurements = wgt_measurements {
				if (measurements.count > 0) {
					do {
						let jsonData = try JSONEncoder().encode(measurements)
						if let jsonString = String(data: jsonData, encoding: .utf8) {
							self.measurementSuccess?(jsonString, true)
						}
						else { self.measurementFailure?(.noMeasurement) }
					}
					catch { self.measurementFailure?(.noMeasurement) }
				}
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
		let uuidString = characteristic.uuid.uuidString.uppercased()
		
		if      obs_device_information.hit(characteristic) { mDIS?.didUpdateValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAT?.didUpdateValue(characteristic) }
		else if obs_weight_scale.hit(characteristic) { mWGT?.didUpdateValue(characteristic) }
		else if obs_current_time.hit(characteristic) { mCTS?.didUpdateValue(characteristic) }
		else {
			log.e ("Unknown: \(uuidString): Do not know this characteristic")
		}
	}
}
