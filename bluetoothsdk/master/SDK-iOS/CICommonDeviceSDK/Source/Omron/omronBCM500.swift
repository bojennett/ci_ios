//
//  omronBCM500.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/9/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class omronBCM500: CICommonDevice {
	internal enum state {
		case idle
		case pair_start
		case pair_connected
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_connected
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS						: obs_device_information?
	internal var mBAS						: obs_battery_service?
	internal var mWSS						: obs_weight_scale?
	internal var mCTS						: obs_current_time?
	//internal var mBCS						: obs_body_composition?
	internal var mCustomService				: omronCustomService?
	internal var mState						: state
	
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
		return [ obs_device_information.scan_service,
				 org_bluetooth_service.battery_service.UUID,
				 org_bluetooth_service.weight_scale.UUID,
				 org_bluetooth_service.current_time.UUID,
				 //org_bluetooth_service.body_composition.UUID,
				 omronCustomService.scan_service
		]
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
		case org_bluetooth_service.device_information.rawValue		 : uuids.append(contentsOf: obs_device_information.discover_characteristics())
		case org_bluetooth_service.battery_service.rawValue			 : uuids.append(contentsOf: obs_battery_service.discover_characteristics())
		case org_bluetooth_service.current_time.rawValue			 : uuids.append(contentsOf: obs_current_time.discover_characteristics())
		case org_bluetooth_service.weight_scale.rawValue			 : uuids.append(contentsOf: obs_weight_scale.discover_characteristics())
		case org_bluetooth_service.body_composition.rawValue		 : uuids.append(contentsOf: obs_body_composition.discover_characteristics())
		case omronCustomService.scan_service.uuidString.uppercased() : uuids.append(contentsOf: omronCustomService.discover_characteristics())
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
		mDIS				= obs_device_information()
		mBAS				= obs_battery_service()
		mWSS				= obs_weight_scale(hasDateTimeCharacteristic: false)
		mCTS				= obs_current_time(hasReferenceTime: false)
		//mBCS				= obs_body_composition()
		mCustomService		= omronCustomService()
		mState				= .idle
		super.init()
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
		case .pair_connected,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_connected,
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
	internal func mCheckReady() {
		var ctsConfigured		= false
		var customConfigured	= false
		var wssConfigured		= false
		//var bcsConfigured		= false
		let bcsConfigured		= true	// I do not know why, but the freaking body composition service is never discovered!!!!

		if let cts = mCTS { ctsConfigured = cts.isConfigured() }
		//if let bcs = mBCS { bcsConfigured = bcs.isConfigured() }
		if let wss = mWSS { wssConfigured = wss.isConfigured() }
		if let custom = mCustomService { customConfigured = custom.isConfigured() }

		if (mState == .pair_connected) {
			if (ctsConfigured && customConfigured && bcsConfigured) { mState = .pair_complete }
		}
		
		if (mState == .measure_connected) {
			if (ctsConfigured && customConfigured && wssConfigured && bcsConfigured) {
				mState = .measure_measure
				//mBCS?.enableMeasurement()
				//mWSS?.enableMeasurement()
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
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		if (mState == .pair_connected) {
			DispatchQueue.main.async { self.progress?(.configuring) }
		}
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic) { mDIS?.didDiscoverCharacteristic(characteristic) }
			else if obs_battery_service.hit(characteristic) { mBAS?.didDiscoverCharacteristic(characteristic) }
			else if obs_weight_scale.hit(characteristic) { mWSS?.didDiscoverCharacteristic(characteristic) }
			//else if obs_body_composition.hit(characteristic) { mBCS?.didDiscoverCharacteristic(characteristic) }
			else if obs_current_time.hit(characteristic) { mCTS?.didDiscoverCharacteristic(characteristic) }
			else if omronCustomService.hit(characteristic) { mCustomService?.didDiscoverCharacteristic(characteristic)}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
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
		else if obs_weight_scale.hit(characteristic) { mWSS?.didUpdateNotificationState(characteristic) }
		//else if obs_body_composition.hit(characteristic) { mBCS?.didUpdateNotificationState(characteristic) }
		else if obs_current_time.hit(characteristic) { mCTS?.didUpdateNotificationState(characteristic) }
		else if omronCustomService.hit(characteristic) { mCustomService?.didUpdateNotificationState(characteristic) }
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
		else if obs_weight_scale.hit(characteristic) { mWSS?.didWriteValue(characteristic) }
		//else if obs_body_composition.hit(characteristic) { mBCS?.didWriteValue(characteristic) }
		else if obs_current_time.hit(characteristic) { mCTS?.didWriteValue(characteristic) }
		else if omronCustomService.hit(characteristic) { mCustomService?.didWriteValue(characteristic)}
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		switch (mState) {
		case .pair_start		:
			self.progress?(.configuring)
			self.mState = .pair_connected
		case .pair_cancelled	: break
		case .measure_start		:
			self.progress?(.configuring)
			self.mState = .measure_connected
		case .measure_cancelled	: break
		default:
			log.e ("Nothing to report for status \(mState) on connection")
		}
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_connected))
		mBAS?.didConnect(peripheral, pairing: (mState == .pair_connected))
		mWSS?.didConnect(peripheral, pairing: (mState == .pair_connected))
		//mBCS?.didConnect(peripheral, pairing: (mState == .pair_connected))
		mCTS?.didConnect(peripheral, pairing: (mState == .pair_connected))
		mCustomService?.didConnect(peripheral, pairing: (mState == .pair_connected))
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
			if      obs_device_information.hit(characteristic) { mDIS?.didUpdateValue(characteristic) }
			else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateValue(characteristic) }
			else if obs_weight_scale.hit(characteristic) { mWSS?.didUpdateValue(characteristic) }
			//else if obs_body_composition.hit(characteristic) { mBCS?.didUpdateValue(characteristic) }
			else if obs_current_time.hit(characteristic) { mCTS?.didUpdateValue(characteristic) }
			else if (omronCustomService.hit(characteristic)) { mCustomService?.didUpdateValue(characteristic) }
			else {
				log.e ("Unknown: \(uuidString)")
			}
		}
		else {
			log.e ("\(uuidString): No data")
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
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("")
		
		mBAS?.didDisconnect()
		mDIS?.didDisconnect()
		mWSS?.didDisconnect()
		//mBCS?.didDisconnect()
		mCTS?.didDisconnect()
		mCustomService?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start,
			 .pair_connected:
			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]				= mBAS?.getAttributes()
			pAttributes[CIAttributeKeys.weight_scale_service.rawValue]			= mWSS?.getAttributes()
			//pAttributes[CIAttributeKeys.body_composition_service.rawValue]		= mBCS?.getAttributes()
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
		case .measure_start,
			 .measure_connected:
			self.measurementFailure?(.noMeasurement)
		case .measure_measure:
			if let custom_measurements = mCustomService?.getMeasurements() {
				if (custom_measurements.count > 0) {
					do {
						let jsonData = try JSONEncoder().encode(custom_measurements)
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
		
		self.progress?(.idle)
		mState = .idle
	}
}
