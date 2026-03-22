//
//  omronbp6350.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 4/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class omronBP: CICommonDevice {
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
	internal var mBPS						: obs_blood_pressure?
	internal var mCTS						: obs_current_time?
	internal var mState						: state
	
	//internal var _customChar				: andCustomCharacteristic?
	//internal var pMeasurements				: [[ String : String ]]!
	
	internal var _customServiceUUID_1		= "ECBE3980-C9A2-11E1-B1BD-0002A5D5C51B"
	internal var _customServiceUUID_2		= "5DF5E817-A945-4F81-89C0-3D4E9759C07C"
	
	//internal var _customCharacteristicUUID	= "233BF001-5A34-1B6D-975C-000D5690ABE4"
		
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return (org_bluetooth_service.blood_pressure.UUID)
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
				 org_bluetooth_service.blood_pressure.UUID,
				 org_bluetooth_service.current_time.UUID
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
		case org_bluetooth_service.device_information.rawValue	: uuids.append(contentsOf: obs_device_information.discover_characteristics())
		case org_bluetooth_service.battery_service.rawValue		: uuids.append(contentsOf: obs_battery_service.discover_characteristics())
		case org_bluetooth_service.current_time.rawValue		: uuids.append(contentsOf: obs_current_time.discover_characteristics())
		case org_bluetooth_service.blood_pressure.rawValue		: break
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
		mBPS				= obs_blood_pressure(hasDateTimeCharacteristic: false)
		mCTS				= obs_current_time(hasReferenceTime: true)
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
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		
		if (mState == .pair_connected) {
			DispatchQueue.main.async { self.progress?(.configuring) }
		}
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic) { mDIS?.didDiscoverCharacteristic(characteristic) }
			else if obs_battery_service.hit(characteristic) { mBAS?.didDiscoverCharacteristic(characteristic) }
			else if obs_blood_pressure.hit(characteristic) { mBPS?.didDiscoverCharacteristic(characteristic) }
			else if obs_current_time.hit(characteristic) { mCTS?.didDiscoverCharacteristic(characteristic) }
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if      obs_device_information.hit(characteristic) { mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didWriteValue(characteristic) }
		else if obs_blood_pressure.hit(characteristic) { mBPS?.didWriteValue(characteristic) }
		else if obs_current_time.hit(characteristic) { mCTS?.didWriteValue(characteristic) }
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
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mBAS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mBPS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mCTS?.didConnect(peripheral, pairing: (mState == .pair_start))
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
		mBPS?.didDisconnect()
		mCTS?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start,
			 .pair_connected:
			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]		= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]		= mBAS?.getAttributes()
			pAttributes[CIAttributeKeys.blood_pressure_service.rawValue]		= mBPS?.getAttributes()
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
			if let bps_measurements = mBPS?.getMeasurements() {
				if (bps_measurements.count > 0) {
					do {
						let jsonData = try JSONEncoder().encode(bps_measurements)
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
			else if obs_blood_pressure.hit(characteristic) {
				if (mState == .measure_connected) { mState = .measure_measure }
				mBPS?.didUpdateValue(characteristic) }
			else if obs_current_time.hit(characteristic) {
				mCTS?.didUpdateValue(characteristic)
				if (mState == .pair_connected) { mState = .pair_complete }
			}
			else {
				log.e ("Unknown: \(uuidString)")
			}
		}
		else {
			log.e ("\(uuidString): No data")
		}
	}
}

