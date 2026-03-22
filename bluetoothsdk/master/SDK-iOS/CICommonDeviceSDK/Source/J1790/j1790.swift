//
//  j1790.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 8/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class j1790: CICommonDevice {
	
	internal enum state {
		case idle
		case pair_start
		case pair_configure
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_configure
		case measure_measure
		case measure_complete
		case measure_cancelled
	}

	internal var mState			: state	= .idle
	
	internal var mHRS			: obs_heart_rate?
	internal var mCustomService	: j1790CustomService?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return j1790CustomService.scan_service
	}

	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ j1790CustomService.scan_service,
				 obs_heart_rate.scan_service ]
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
		case org_bluetooth_service.heart_rate.rawValue					: uuids.append(contentsOf: obs_heart_rate.discover_characteristics())
		case j1790CustomService.scan_service.uuidString.uppercased()	: uuids.append(contentsOf: j1790CustomService.discover_characteristics())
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
	override init() {
		mState				= .idle
		mHRS				= obs_heart_rate()
		mCustomService		= j1790CustomService()

		super.init()
		
		mCustomService?.configured = { self.mCheckConfigured() }
		
		mCustomService?.measurementReceived = {
			if (self.mState == .measure_measure) {
				self.mState = .measure_complete
				self.oktoDisconnect?(false)
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// If all attributes are available, then go ahead and quit
	//
	//--------------------------------------------------------------------------------
	internal func mCheckConfigured() {
		if (mState == .pair_configure) {
			if let hrs = mHRS, let custom = mCustomService {
				if (hrs.isConfigured() && custom.isConfigured()) {
					if (custom.configureFailed()) { mState = .pair_configure }
					else { mState = .pair_complete }
					self.oktoDisconnect?(false)
				}
			}
		}
		else if (mState == .measure_configure) {
			mState = .measure_measure
			self.progress?(.measuring)
			mCustomService?.measure()
		}
		else if (mState == .measure_measure) {
			// do nothing... we're still measuring
		}
		else {
			log.e ("Do not know what to do in state \(mState)")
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
			 .measure_complete,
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		if (mState == .pair_cancelled) { return }
		if (mState == .measure_cancelled) { return }

		switch (mState) {
		case .pair_start:		self.progress?(.configuring)
		case .measure_start:	self.progress?(.configuring)
		default:
			log.e ("Nothing to report for status \(mState) on connection")
		}

		mHRS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mCustomService?.didConnect(peripheral, pairing: (mState == .pair_start))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		switch (mState) {
		case .pair_start,
			 .pair_configure:
			mState = .pair_configure
			self.progress?(.configuring)
		case .measure_start,
			 .measure_configure:
			mState = .measure_configure
			self.progress?(.configuring)
		default:
			log.e ("didDiscoverCharacteristics: Do not know what to do in state: \(mState)")
		}
		
		for characteristic in characteristics {
			let uuidString = characteristic.prettyID()
			if      obs_heart_rate.hit(characteristic)			{ mHRS?.didDiscoverCharacteristic(characteristic) }
			else if j1790CustomService.hit(characteristic)		{
				mCustomService?.didDiscoverCharacteristic(characteristic)
			}
			else {
				log.e ("discovered unknown characteristics: \(uuidString)")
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic, error: Error?) {
		let uuidString = characteristic.prettyID()
		if      obs_heart_rate.hit(characteristic)			{ mHRS?.didUpdateNotificationState(characteristic) }
		else if j1790CustomService.hit(characteristic)		{
			mCustomService?.didUpdateNotificationState(characteristic)
		}
		else {
			log.e ("didUpdateNotificationState unknown characteristics: \(uuidString)")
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
		
		let uuidString = characteristic.prettyID()
		if      obs_heart_rate.hit(characteristic)			{ mHRS?.didWriteValue(characteristic) }
		else if j1790CustomService.hit(characteristic)		{ mCustomService?.didWriteValue(characteristic) }
		else {
			log.e ("didWriteValue unknown characteristics: \(uuidString)")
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
		
		if let _ = characteristic.value {
			if      obs_heart_rate.hit(characteristic)		{ mHRS?.didUpdateValue(characteristic) }
			else if j1790CustomService.hit(characteristic)	{ mCustomService?.didUpdateValue(characteristic) }
			else {
				log.e ("Unknown: \(uuidString)")
			}
		}
		else {
			log.e ("\(uuidString): No data")
		}
		
		mCheckConfigured()
	}


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
				
		mHRS?.didDisconnect()
				
		switch (mState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_configure:		self.pairingFailure?(.peripheralConfigError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier
			
			let serviceAttributes	= mCustomService?.getAttributes()
			serviceAttributes?.forEach { custom[$0] = $1 }
			
			pAttributes				= [ String : [ String : String ] ]()
			pAttributes["HRS"]		= mHRS?.getAttributes()
			pAttributes[CIAttributeKeys.custom.rawValue]	= custom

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
		case .measure_configure,
			 .measure_start,
			 .measure_measure:		self.measurementFailure?(.bluetoothCommunicationError)
		case .measure_complete:
			if let measurements	= mCustomService?.getMeasurements() {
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

		case .measure_cancelled:	self.measurementFailure?(.cancelled)
		}
		
		self.progress?(.idle)
		mState = .idle
	}

}
