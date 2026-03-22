//
//  adfB38A.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB38A: adfCommon {
	
	internal var mDIS			: obs_device_information?
	internal var mBAS			: obs_battery_service?
	internal var mHTS			: obs_health_thermometer?
	
	internal var mHTSConfigured	: Bool
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return obs_health_thermometer.scan_service
	}

	//--------------------------------------------------------------------------------
	//
	// Return the services to process.  Make sure the DIS is first, as we need to
	// have the serial number for the device prior to things like pairing or taking
	// a measurement
	//
	//--------------------------------------------------------------------------------
	override var discover_services	: [ CBUUID ] {
		return [ obs_health_thermometer.scan_service,
				 obs_battery_service.scan_service,
				 obs_device_information.scan_service ]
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
		case org_bluetooth_service.health_thermometer.rawValue	: uuids.append(contentsOf: obs_health_thermometer.discover_characteristics())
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
		mHTS				= obs_health_thermometer()
		
		mHTSConfigured		= false

		super.init()

		pDISConfigured		= false
		pBASConfigured		= false
		
		mDIS?.allConfigured = {
			self.pDISConfigured = true
			self.mCheckConfigured()
		}
		
		mBAS?.allConfigured = {
			self.pBASConfigured = true
			self.mCheckConfigured()
		}
		
		mHTS?.allConfigured	= {
			self.mHTSConfigured	= true
			self.mCheckConfigured()
		}

	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// If all attributes are available, then go ahead and quit
	//
	//--------------------------------------------------------------------------------
	func mCheckConfigured() {
		if (pState == .pair_configure) {
			if (pDISConfigured && pBASConfigured && mHTSConfigured) {
				pState = .pair_complete
				self.oktoDisconnect?(false)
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
		
		mDIS?.didConnect(peripheral, pairing: (pState == .pair_start))
		mBAS?.didConnect(peripheral, pairing: (pState == .pair_start))
		mHTS?.didConnect(peripheral, pairing: (pState == .pair_start))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristics(_ characteristics: [ CBCharacteristic ]) {
		super.didDiscoverCharacteristics(characteristics)
		
		for characteristic in characteristics {
			let uuidString = characteristic.prettyID()
			if      obs_device_information.hit(characteristic)	{ mDIS?.didDiscoverCharacteristic(characteristic) }
			else if obs_battery_service.hit(characteristic)		{ mBAS?.didDiscoverCharacteristic(characteristic) }
			else if obs_health_thermometer.hit(characteristic)	{ mHTS?.didDiscoverCharacteristic(characteristic) }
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
		if      obs_device_information.hit(characteristic)	{ mDIS?.didUpdateNotificationState(characteristic) }
		else if obs_battery_service.hit(characteristic)		{ mBAS?.didUpdateNotificationState(characteristic) }
		else if obs_health_thermometer.hit(characteristic)	{
			mHTS?.didUpdateNotificationState(characteristic)
			pState = .measure_measure	// Got here because we enabled notifications (meaning taking a measurement)
			self.progress?(.measuring)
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
		if      obs_device_information.hit(characteristic)	{ mDIS?.didWriteValue(characteristic) }
		else if obs_battery_service.hit(characteristic)		{ mBAS?.didWriteValue(characteristic) }
		else if obs_health_thermometer.hit(characteristic)	{ mHTS?.didWriteValue(characteristic) }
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
			if      obs_device_information.hit(characteristic)	{ mDIS?.didUpdateValue(characteristic) }
			else if obs_battery_service.hit(characteristic)		{ mBAS?.didUpdateValue(characteristic) }
			else if obs_health_thermometer.hit(characteristic)	{
				mHTS?.didUpdateValue(characteristic)
				if (pState == .measure_measure) {
					pState = .measure_complete
					self.oktoDisconnect?(false)
				}
			}
			else {
				log.e ("Unknown: \(uuidString)")
			}
		}
		else {
			log.e ("\(uuidString): No data")
		}
		
		self.mCheckConfigured()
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
		
		mBAS?.didDisconnect()
		mDIS?.didDisconnect()
		mHTS?.didDisconnect()
		
		if (pState == .pair_complete) {
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS?.getAttributes()
			pAttributes[CIAttributeKeys.battery_service.rawValue]				= mBAS?.getAttributes()
			pAttributes[CIAttributeKeys.health_thermometer_service.rawValue]	= mHTS?.getAttributes()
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
		}
		
		if (pState == .measure_complete) {
			if let measurements = mHTS?.getMeasurements() {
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
		}
		
		super.didDisconnect()
	}

}
