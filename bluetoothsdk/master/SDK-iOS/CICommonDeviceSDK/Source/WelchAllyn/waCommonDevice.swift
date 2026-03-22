//
//  waCommonDevice.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/19/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

class waCommonDevice: CICommonDevice {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum state {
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
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum serviceUUID: String {
		case rpmScale100		= "7802"
		case sureBP				= "7809"
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum characteristicUUID: String {
		case weightMeasurement	= "8A21"
		case bpMeasurement		= "8A91"
		case batteryStatus		= "8A22"
		case xferAppToDevice	= "8A81"
		case xferDeviceToApp	= "8A82"
	}
	
	internal var _state		: state
	internal var _dis		: obs_device_information?
	internal var mService	: waCommonService?
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		_dis			= obs_device_information()
		_state			= .idle
	}

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func pair() {
		_state = .pair_start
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
		
		if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
			if let passwordString = custom["password"] {
				if let password = UInt32(passwordString) {
					mService?.setPassword(password)
					_state = .measure_start
					self.progress?(.searching)
				}
				else {
					self.measurementFailure?(.initializationError)
				}
			}
			else {
				self.measurementFailure?(.initializationError)
			}
		}
		else {
			self.measurementFailure?(.initializationError)
		}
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
		
		log.e ("Current state is \(_state)")
		
		switch (_state) {
		case .idle: break
		case .pair_start:
			_state = .idle
			self.pairingFailure?(.cancelled)
		case .pair_configure,
			 .pair_complete,
			 .pair_cancelled:
			_state = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			_state = .idle
			self.measurementFailure?(.cancelled)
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
	override func didConnect(_ peripheral: CBPeripheral) {
		super.didConnect(peripheral)
		
		switch (_state) {
		case .pair_start:
			_dis?.didConnect(peripheral, pairing: true)
			mService?.didConnect(peripheral, pairing: true)
			self.progress?(.configuring)
		case .measure_start:
			_dis?.didConnect(peripheral, pairing: false)
			mService?.didConnect(peripheral, pairing: false)
			self.progress?(.configuring)
		case .pair_cancelled,
			 .measure_cancelled:
			self.oktoDisconnect?(false)
			return
		default: log.e ("Do not know what to do in state \(_state)")
		}
		
		mService?.configuring	= {
			self.progress?(.configuring)
			switch (self._state) {
			case .pair_start	: self._state = .pair_configure
			case .measure_start	: self._state = .measure_configure
			default: log.e ("Service configuring: Do not know what to do in state \(self._state)")
			}
		}
		
		mService?.measuring		= {
			if (self._state == .measure_configure) {
				self._state = .measure_measure
			}
			else {
				log.e ("Service measuring: Do not know what to do in state \(self._state)")
			}
		}
		
		mService?.complete		= {
			switch (self._state) {
			case .pair_configure:
				self._state = .pair_complete
				self.oktoDisconnect?(false)
			case .measure_measure:
				self.oktoDisconnect?(false)
			default: log.e ("Service complete: Do not know what to do in state \(self._state)")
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
	override func didDisconnect() {
		super.didDisconnect()
		log.v ("")
		
		var xfer_error		= CIErrorCode.none
		if let service = mService {
			xfer_error		= service.getErrorCode()
		}
		else {
			xfer_error		= .bluetoothCommunicationError
		}
		
		_dis?.didDisconnect()
		mService?.didDisconnect()
		
		switch (_state) {
		case .idle: break
		case .pair_start:		self.pairingFailure?(.initializationError)
		case .pair_configure:	self.pairingFailure?(.peripheralConfigError)
		case .pair_complete:
			if (xfer_error == .none) {
				var custom				= [ String : String ]()
				if let service = mService {
					custom["password"]		= String (format: "%u", service.getPassword())
					custom["identifier"]	= pIdentifier
					
					pAttributes				= [ String : [ String : String ] ]()
					pAttributes[CIAttributeKeys.device_information_service.rawValue]	= _dis?.getAttributes()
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
				}
				else {
					self.pairingFailure?(.peripheralTokenUnreadable)
				}
			}
			else {
				self.pairingFailure?(xfer_error)
			}
		case .pair_cancelled:		self.pairingFailure?(.cancelled)
			
		case .measure_start:		self.measurementFailure?(.initializationError)
		case .measure_configure:	self.measurementFailure?(.peripheralConfigError)
		case .measure_measure:
			if (xfer_error == .none) {
				if let service = mService {
					let measurements = service.getMeasurements()
					if (measurements.count > 0) {
						do {
							let jsonData = try JSONEncoder().encode(measurements)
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
					self.measurementFailure?(.peripheralTokenUnreadable)
				}
			}
			else {
				self.measurementFailure?(xfer_error)
			}
		case .measure_cancelled:		self.measurementFailure?(.cancelled)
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
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic)	{ _dis?.didDiscoverCharacteristic(characteristic)		}
			else if waCommonService.hit(characteristic)			{ mService?.didDiscoverCharacteristic(characteristic)	}
			else {
				log.e ("Unknown \(characteristic.prettyID())")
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
		if (obs_device_information.hit(characteristic)) { _dis?.didWriteValue(characteristic) }
		else if (waCommonService.hit(characteristic)) { mService?.didWriteValue(characteristic) }
		else {
			log.e("Unknown \(characteristic.prettyID())")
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
		if let value = characteristic.value {
			if obs_device_information.hit(characteristic) { _dis?.didUpdateValue(characteristic) }
			else if (waCommonService.hit(characteristic)) { mService?.didUpdateValue(characteristic)}
			else {
				log.v ("Unknown: \(characteristic.prettyID()): \(ciUtilities.hexStringFrom(value))")
			}
		}
		else {
			log.v ("No data: \(characteristic.prettyID())")
		}
	}
}
