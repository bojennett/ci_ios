//
//  andBP4.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/28/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class and651BLE: CICommonDevice {	
	internal enum state {
		case idle
		case pair_start
		case pair_time
		case pair_set_buffer_size
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_time
		case measure_enable
		case measure_measure
		case measure_cancelled
	}
	
	internal var mDIS						: obs_device_information?
	internal var mBAS						: obs_battery_service?
	internal var mBPS						: obs_blood_pressure?
	internal var mState						: state
	
	internal var mService					: and651CustomService?
			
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
				 and651CustomService.scan_service]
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
		case and651CustomService.scan_service.uuidString		: uuids.append(contentsOf: and651CustomService.discover_characteristics())
		case org_bluetooth_service.device_information.rawValue	: uuids.append(contentsOf: obs_device_information.discover_characteristics())
		case org_bluetooth_service.battery_service.rawValue		: uuids.append(contentsOf: obs_battery_service.discover_characteristics())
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
		mDIS		= obs_device_information()
		mBAS		= obs_battery_service()
		mBPS		= obs_blood_pressure(hasDateTimeCharacteristic: true)
		mService	= and651CustomService()
		mState		= .idle
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		super.pair()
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
		log.v ("Current state is: \(mState)")

		switch (mState) {
		case .idle: break
		case .pair_start:
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_time,
			 .pair_set_buffer_size,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_time,
			 .measure_enable,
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
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic) { mDIS?.didDiscoverCharacteristic(characteristic) }
			else if obs_battery_service.hit(characteristic) { mBAS?.didDiscoverCharacteristic(characteristic) }
			else if obs_blood_pressure.hit(characteristic) { mBPS?.didDiscoverCharacteristic(characteristic) }
			else if and651CustomService.hit(characteristic) {
				mService?.didDiscoverCharacteristic(characteristic)
				switch (self.mState) {
				case .pair_start:
					self.mState	= .pair_time
					self.progress?(.configuring)
					mService?.writeTimeCommand()
				case .measure_start:
					self.mState	= .measure_time
					self.progress?(.configuring)
					mService?.writeTimeCommand()
				default:
					log.e ("Don't know what to do in this state: \(self.mState)")
					mService?.writeDisconnect()
				}
			}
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		switch (mState) {
		case .pair_start: self.progress?(.configuring)
		case .measure_start:
			self.progress?(.configuring)
			
		case .pair_cancelled,
			 .measure_cancelled:
			self.oktoDisconnect?(false)
			return
		default: log.e ("Do not know what to do in state \(mState)")
		}

		mDIS?.didConnect(peripheral, pairing: true)
		mBAS?.didConnect(peripheral, pairing: pPairing)
		mBPS?.didConnect(peripheral, pairing: pPairing)
		mService?.didConnect(peripheral, pairing: true)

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
		log.v ("State = \(mState)")
				
		mBAS?.didDisconnect()
		mDIS?.didDisconnect()
		mBPS?.didDisconnect()
		mService?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_time:			self.pairingFailure?(.peripheralConfigError)
		case .pair_set_buffer_size:	self.pairingFailure?(.peripheralConfigError)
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
		case .measure_time,
			 .measure_start,
			 .measure_enable:	self.measurementFailure?(.bluetoothCommunicationError)
		case .measure_measure:
			let bps_measurements	= mBPS?.getMeasurements()

			if let bps_measurements = bps_measurements {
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if      obs_device_information.hit(characteristic) { mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didWriteValue(characteristic) }
		else if obs_blood_pressure.hit(characteristic) { mBPS?.didWriteValue(characteristic) }
		else if and651CustomService.hit(characteristic) {
			mService?.didWriteValue(characteristic)
			
			switch (mState) {
			case .pair_time:
				mState = .pair_set_buffer_size
				mService?.setBufferSize(30)
			case .pair_set_buffer_size:
				mState		= .pair_complete
				mService?.writeDisconnect()
				break
			case .measure_time:
				mState		= .measure_enable
				mService?.writeEnableAllData()
			case .measure_enable:
				mState		= .measure_measure
				self.progress?(.measuring)
				mBPS?.enableMeasurements()
			default:
				log.e ("Incorrectly got write in \(mState) state")
				mService?.writeDisconnect()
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
		let uuidString = characteristic.prettyID()
		
		if let _ = characteristic.value {
			if      obs_device_information.hit(characteristic) { mDIS?.didUpdateValue(characteristic) }
			else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateValue(characteristic) }
			else if obs_blood_pressure.hit(characteristic) { mBPS?.didUpdateValue(characteristic) }
			else if and651CustomService.hit(characteristic) { mService?.didUpdateValue(characteristic) }
			else {
				log.e ("Unknown \(uuidString)")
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
		if      obs_device_information.hit(characteristic) { mDIS?.didUpdateNotificationState(characteristic) }
		else if obs_battery_service.hit(characteristic) { mBAS?.didUpdateNotificationState(characteristic) }
		else if obs_blood_pressure.hit(characteristic) { mBPS?.didUpdateNotificationState(characteristic) }
		else if and651CustomService.hit(characteristic) { mService?.didUpdateNotificationState(characteristic) }
		else {
			log.e ("Unknown \(characteristic.prettyID())")
		}
	}
}

