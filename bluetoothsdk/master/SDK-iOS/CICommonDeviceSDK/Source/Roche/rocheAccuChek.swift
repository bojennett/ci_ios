//
//  rocheAccuChek.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class rocheAccuChek: CICommonDevice {	
	internal enum state {
		case idle
		case pair_start
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS				: obs_device_information?
	internal var mGLS				: obs_glucose?
	internal var mState				: state
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return CBUUID(string: org_bluetooth_service.glucose.rawValue)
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
				 org_bluetooth_service.current_time.UUID,
				 org_bluetooth_service.generic_attribute.UUID,	// Don't look for characteristics under here right now!
				 org_bluetooth_service.glucose.UUID ]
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
	
		if let enumService = org_bluetooth_service(rawValue: service) {
			switch (enumService) {
			case org_bluetooth_service.device_information	: uuids.append(contentsOf: obs_device_information.discover_characteristics())
			case org_bluetooth_service.glucose				:
				uuids.append(org_bluetooth_characteristic.glucose_feature.UUID)
				uuids.append(org_bluetooth_characteristic.glucose_measurement.UUID)
				uuids.append(org_bluetooth_characteristic.record_access_control_point.UUID)
			default: break
			}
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
		mDIS				= obs_device_information()
		mGLS				= obs_glucose()
		mState				= .idle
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
		super.cancel()
		
		switch (mState) {
		case .idle: break
		case .pair_start,
			 .pair_complete:
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_cancelled:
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
		
		for characteristic in characteristics {
			let uuidString	= characteristic.prettyID()
			if      obs_device_information.hit(characteristic)	{ mDIS?.didDiscoverCharacteristic(characteristic) }
			else if obs_glucose.hit(characteristic)				{ mGLS?.didDiscoverCharacteristic(characteristic) }
			else {
				log.e ("didDiscoverCharacteristics (UNKNOWN): \(uuidString)")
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if      obs_device_information.hit(characteristic)	{ mDIS?.didWriteValue(characteristic) }
		else if obs_glucose.hit(characteristic)				{ mGLS?.didWriteValue(characteristic)}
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
			log.e ("Nothing to report for status \(mState) on connection")
		}
		
		mGLS?.okToDisconnect		= { self.oktoDisconnect?(false) }	// won't ever be due to cancel because of checks above
		mGLS?.pairComplete			= { if (self.mState == .pair_start) { self.mState = .pair_complete } }
		mGLS?.measurementReceived	= {
			if (self.mState == .measure_start) {
				self.mState = .measure_measure
				self.progress?(.measuring)
			}
		}
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mGLS?.didConnect(peripheral, pairing: (mState == .pair_start))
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
		
		mGLS?.didDisconnect()
		mDIS?.didDisconnect()
		
		switch (mState) {
		case .idle: break
		case .pair_start: self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.glucose_service.rawValue]				= mGLS?.getAttributes()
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
			catch { self.pairingFailure?(.peripheralTokenUnreadable) }
		case .pair_cancelled: self.pairingFailure?(.cancelled)
			
		case .measure_start: self.measurementFailure?(.noMeasurement)
		case .measure_measure:
			if let gls_measurements = mGLS?.getMeasurements() {
				if (gls_measurements.count == 0) { self.measurementFailure?(.noMeasurement) }
				else {
					do {
						let jsonMeasurements	= try JSONEncoder().encode(gls_measurements)
						if let jsonMeasurementsString = String(data: jsonMeasurements, encoding: .utf8) {
							self.measurementSuccess?(jsonMeasurementsString, true)
						}
						else { self.measurementFailure?(.noMeasurement) }
					}
					catch { self.measurementFailure?(.noMeasurement) }
				}
			}
			else { self.measurementFailure?(.noMeasurement) }
		case .measure_cancelled: self.measurementFailure?(.cancelled)
		}
		
		mState = .idle
		self.progress?(.idle)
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
			if      obs_device_information.hit(characteristic)	{ mDIS?.didUpdateValue(characteristic) }
			else if obs_glucose.hit(characteristic)				{ mGLS?.didUpdateValue(characteristic) }
			else {
				log.e ("Unknown: \(uuidString)")
			}
		}
		else {
			log.e ("\(uuidString): No data")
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
		if obs_device_information.hit(characteristic)	{ mDIS?.didUpdateNotificationState(characteristic) }
		else if obs_glucose.hit(characteristic)			{ mGLS?.didUpdateNotificationState(characteristic) }
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
}

