//
//  obs_pulse_oximeter.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/9/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_pulse_oximeter: ci_obs_template {
	internal var _poxFeaturesChar			: obc_plx_features
	internal var _spotCheckMeasurementChar	: obc_plx_spot_check_measurement
	
	var okToDisconnect: (()->())?
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.pulse_oximeter.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append(org_bluetooth_characteristic.plx_spot_check_measurement.UUID)
		uuids.append(org_bluetooth_characteristic.plx_continuous_measurement.UUID)
		uuids.append(org_bluetooth_characteristic.plx_features.UUID)
		uuids.append(org_bluetooth_characteristic.record_access_control_point.UUID)

		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .plx_spot_check_measurement,
				 .plx_continuous_measurement,
				 .plx_features,
				 .record_access_control_point	: return true
			default: return false
			}
		}
				
		return false
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		_poxFeaturesChar			= obc_plx_features()
		_spotCheckMeasurementChar	= obc_plx_spot_check_measurement()
    super.init()
		//_pairing					= false
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didConnect(_ peripheral: CBPeripheral, pairing: Bool) {
		log.v ("didConnect")
		super.didConnect(peripheral, pairing: pairing)
		//_peripheral	= peripheral
		//_pairing	= pairing
		
		// POX Spot Check Measurement Callback
		_spotCheckMeasurementChar.measurementReceived	= { self.okToDisconnect?() }
	}
	
	override func getAttributes() -> [ String : String ] { return _poxFeaturesChar.getAttributes() }
	override func getMeasurements() -> [[ String : String ]] { return _spotCheckMeasurementChar.getMeasurements() }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("didDisconnect")
		_poxFeaturesChar.didDisconnect()
		_spotCheckMeasurementChar.didDisconnect()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
    guard let peripheral = pPeripheral else {
      log.e ("didDiscoverCharacteristic: (Missing Peripheral)")
      return
    }
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .plx_spot_check_measurement	:
				_spotCheckMeasurementChar.didDiscover(peripheral, characteristic: characteristic)
				peripheral.setNotifyValue(true, for: characteristic)
			case .plx_continuous_measurement	: break
			case .plx_features					:
				_poxFeaturesChar.didDiscover(peripheral, characteristic: characteristic)
				if (pPairing) { _poxFeaturesChar.read() }
			case .record_access_control_point	: break
			default:
				log.e ("Unknown: \(enumUUID)")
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
	override func didUpdateNotificationState(_ characteristic: CBCharacteristic) {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .plx_spot_check_measurement	: _spotCheckMeasurementChar.didUpdateNotificationState(characteristic.isNotifying)
			case .plx_continuous_measurement	: log.v ("Do nothing: \(enumUUID)")
			case .plx_features					: _poxFeaturesChar.didUpdateNotificationState(characteristic.isNotifying)
			case .record_access_control_point	: log.v ("Do nothing: \(enumUUID)")
			default:
				log.e ("Unknown: \(enumUUID)")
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
		if let value = characteristic.value {
			if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				switch (enumUUID) {
				case .plx_spot_check_measurement	: _spotCheckMeasurementChar.didUpdateValue(value)
				case .plx_continuous_measurement	: break
				case .plx_features					: _poxFeaturesChar.didUpdateValue(value)
				case .record_access_control_point	: break
				default:
					log.e ("Unknown: \(enumUUID)")
				}
			}
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
		}
	}
}
