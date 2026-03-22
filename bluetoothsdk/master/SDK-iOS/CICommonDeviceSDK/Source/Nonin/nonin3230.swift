//
//  nonin3230.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/9/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class nonin3230: CICommonDevice {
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
	
	internal var _dis					: obs_device_information?
	internal var _bas					: obs_battery_service?
	internal var _cts					: obs_current_time?
	internal var _pox					: obs_pulse_oximeter?
	internal var _state					: state = .idle
		
	internal var mGotCTSWrite			: Bool
	internal var mGotPOXFeaturesRead	: Bool

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum characteristicUUID: String {
		case custom				= "233BF001-5A34-1B6d-975C-000d5690ABE4"	// TODO: Not it!
	}
		
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return org_bluetooth_service.pulse_oximeter.UUID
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
				 obs_battery_service.scan_service,
				 obs_current_time.scan_service,
				 obs_pulse_oximeter.scan_service ]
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
		
		if let uuid = org_bluetooth_service(rawValue: service.uppercased()) {
			switch (uuid) {
			case .device_information:	uuids.append(contentsOf: obs_device_information.discover_characteristics())
			case .current_time:			uuids.append(contentsOf: obs_current_time.discover_characteristics())
			case .battery_service:		uuids.append(contentsOf: obs_battery_service.discover_characteristics())
			case .pulse_oximeter:		uuids.append(contentsOf: obs_pulse_oximeter.discover_characteristics())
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
		_dis				= obs_device_information()
		_bas				= obs_battery_service()
		_cts				= obs_current_time(hasReferenceTime: true)
		_pox				= obs_pulse_oximeter()
		_state				= .idle
		mGotCTSWrite		= false
		mGotPOXFeaturesRead	= false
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
		_state				= .pair_start
		self.progress?(.searching)
		_pox?.okToDisconnect	= { self.oktoDisconnect?(false) }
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
		_state				= .measure_start
		self.progress?(.searching)
		_pox?.okToDisconnect	= { self.oktoDisconnect?(false) }
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func cancel() {
		log.v ("Cancel called: Current state is: \(_state)")

		switch (_state) {
		case .idle: break
		case .pair_start:
			self.pairingFailure?(.cancelled)
			_state = .idle
		case .pair_configure,
			 .pair_complete,
			 .pair_cancelled:
			_state = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			self.measurementFailure?(.cancelled)
			_state = .idle
		case .measure_configure,
			 .measure_measure,
			 .measure_cancelled:
			_state = .measure_cancelled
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
		
		switch (_state) {
		case .pair_start,
			 .pair_configure:
			_state = .pair_configure
			self.progress?(.configuring)
		case .measure_start,
			 .measure_configure:
			_state = .measure_configure
			self.progress?(.configuring)
		default:
			log.e ("didDiscoverCharacteristics: Do not know what to do in state: \(_state)")
		}
		
		for characteristic in characteristics {
			let uuidString = characteristic.prettyID()
			if      obs_device_information.hit(characteristic) { _dis?.didDiscoverCharacteristic(characteristic) }
			else if obs_battery_service.hit(characteristic) { _bas?.didDiscoverCharacteristic(characteristic) }
			else if obs_current_time.hit(characteristic) { _cts?.didDiscoverCharacteristic(characteristic) }
			else if obs_pulse_oximeter.hit(characteristic) { _pox?.didDiscoverCharacteristic(characteristic) }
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
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		let uuidString = characteristic.prettyID()

		if      obs_device_information.hit(characteristic) { _dis?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic) { _bas?.didWriteValue(characteristic) }
		else if obs_pulse_oximeter.hit(characteristic) { _pox?.didWriteValue(characteristic) }
		else if obs_current_time.hit(characteristic) {
			_cts?.didWriteValue(characteristic)
			mGotCTSWrite	= true
			
			// Means i've written the current time
			switch (_state) {
			case .pair_configure:		_checkOKToDisconnect()
			case .measure_configure:
				self.progress?(.measuring)
				_state	= .measure_measure
			default:
				log.e ("\(uuidString) - Do not know what to do in state \(_state)")
			}
		}
		else {
			log.e ("Unknown: \(uuidString)")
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
		
		switch (_state) {
		case .pair_start		: self.progress?(.configuring)
		case .pair_cancelled	: return
		case .measure_start		: self.progress?(.configuring)
		case .measure_cancelled	: return
		default:
			log.e ("Nothing to report for status \(_state) on connection")
		}
		
		_dis?.didConnect(peripheral, pairing: pPairing)
		_bas?.didConnect(peripheral, pairing: pPairing)
		_cts?.didConnect(peripheral, pairing: pPairing)
		_pox?.didConnect(peripheral, pairing: pPairing)		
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
		
		_cts?.didDisconnect()
		_dis?.didDisconnect()
		_bas?.didDisconnect()
		_pox?.didDisconnect()
		
		switch (_state) {
		case .idle:					break
		case .pair_start:			self.pairingFailure?(.initializationError)
		case .pair_configure:		self.pairingFailure?(.peripheralConfigError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]		= _dis?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]		= _bas?.getAttributes()
			pAttributes[CIAttributeKeys.pulse_ox_service.rawValue]		= _pox?.getAttributes()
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
			 .measure_configure:	self.measurementFailure?(.noMeasurement)
		case .measure_measure:
			if let pox_measurements = _pox?.getMeasurements() {
				if (pox_measurements.count > 0) {
					do {
						let jsonData = try JSONEncoder().encode(pox_measurements)
						if let jsonString = String(data: jsonData, encoding: .utf8) {
							self.measurementSuccess?(jsonString, true)
						}
						else {
							self.measurementFailure?(.peripheralTokenUnreadable)
						}
					}
					catch {
						self.measurementFailure?(.peripheralTokenUnreadable)
					}
				}
				else {
					self.measurementFailure?(.noMeasurement)
				}
			}
			else {
				self.measurementFailure?(.noMeasurement)
			}
		case .measure_cancelled:	self.measurementFailure?(.cancelled)
		}
		
		_state = .idle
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
		
		if let value = characteristic.value {
			if      obs_device_information.hit(characteristic) { _dis?.didUpdateValue(characteristic) }
			else if obs_battery_service.hit(characteristic) { _bas?.didUpdateValue(characteristic) }
			else if obs_current_time.hit(characteristic) { _cts?.didUpdateValue(characteristic) }
			else if obs_pulse_oximeter.hit(characteristic) {
				_pox?.didUpdateValue(characteristic)
				mGotPOXFeaturesRead	= true	// May also be set due to getting a measurement, but features read will occur first
				_checkOKToDisconnect()
			}
			else {
				if let uuid = characteristicUUID(rawValue: uuidString) {
					switch (uuid) {
					case .custom:
						log.v ("\(uuid): \(ciUtilities.hexStringFrom(value))")
					}
				}
				else {
					log.e ("Unknown: \(uuidString)")
				}
			}
		}
		else {
			log.e ("\(uuidString): No data")
		}
	}
}

extension nonin3230 {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func _checkOKToDisconnect() {
		if (_state == .pair_configure) {
			if (mGotCTSWrite && mGotPOXFeaturesRead) {
				_state	= .pair_complete;
				self.oktoDisconnect?(false)
			}
		}
	}
	

}
