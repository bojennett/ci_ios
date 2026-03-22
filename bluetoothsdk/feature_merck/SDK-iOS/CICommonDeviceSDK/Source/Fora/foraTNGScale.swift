//
//  foraTNGScale.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class foraTNGScale: CICommonDevice {
	internal enum state {
		case idle
		case pair_start
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS					: obs_device_information?
	internal var mBAS					: obs_battery_service?
	internal var mService				: foraTNGScaleService?
	internal var mState					: state

	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return (org_bluetooth_service.health_thermometer.UUID)
	}
	
	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_device_information.scan_service,
				 obs_health_thermometer.scan_service,
				 obs_battery_service.scan_service,
				 foraTNGScaleService.scan_service ]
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
		mBAS				= obs_battery_service()
		mService			= foraTNGScaleService()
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
		mService?.measurementReceived	= {
			//self.oktoDisconnect?(false)
		}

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
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic)	{ mDIS?.didDiscoverCharacteristic(characteristic)		}
			else if obs_battery_service.hit(characteristic)		{ mBAS?.didDiscoverCharacteristic(characteristic)		}
			else if foraTNGScaleService.hit(characteristic)		{ mService?.didDiscoverCharacteristic(characteristic)	}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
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
		if      obs_device_information.hit(characteristic)	{ mDIS?.didUpdateNotificationState(characteristic)		}
		else if obs_battery_service.hit(characteristic)		{ mBAS?.didUpdateNotificationState(characteristic)		}
		else if foraTNGScaleService.hit(characteristic)		{ mService?.didUpdateNotificationState(characteristic)	}
		else {
			log.e ("didUpdateNotificationState unknown characteristics: \(uuidString)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Note: Do not care about the thermometer... It's just used for advertising
	// apparently, and it does not have all the things it needs to be considered
	// configured by the HTS class.
	//
	//--------------------------------------------------------------------------------
	func mCheckConfigured() {
		if let service = mService, let dis = mDIS, let bas = mBAS {
			if (mState == .pair_start) {
				if (service.isConfigured() && dis.isConfigured() && bas.isConfigured()) {
					mState = .pair_complete
					self.oktoDisconnect?(false)
				}
			}
			
			else if (mState == .measure_start) {
				mState = .measure_measure
				self.progress?(.measuring)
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
		let uuidString = characteristic.prettyID()
		if      obs_device_information.hit(characteristic)	{ mDIS?.didWriteValue(characteristic)		}
		else if obs_battery_service.hit(characteristic)		{ mBAS?.didWriteValue(characteristic)		}
		else if foraTNGScaleService.hit(characteristic)		{ mService?.didWriteValue(characteristic)	}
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
			if obs_device_information.hit(characteristic) {
				mDIS?.didUpdateValue(characteristic)
				mCheckConfigured()
			}
			else if obs_battery_service.hit(characteristic) {
				mBAS?.didUpdateValue(characteristic)
				mCheckConfigured()
			}
			else if foraTNGSPO2Service.hit(characteristic) {
				mService?.didUpdateValue(characteristic)
				mCheckConfigured()
			}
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
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mBAS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mService?.didConnect(peripheral, pairing: (mState == .pair_start))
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
		
		mDIS?.didDisconnect()
		mBAS?.didDisconnect()
		mService?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]		= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]		= mBAS?.getAttributes()
			pAttributes["Service"]	= mService?.getAttributes()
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
			
		case .pair_cancelled:	self.pairingFailure?(.cancelled)
		case .measure_start:	self.measurementFailure?(.bluetoothCommunicationError)
		case .measure_measure:
			if let measurements = mService?.getMeasurements() {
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
		
		mState = .idle
		self.progress?(.idle)
	}
}
