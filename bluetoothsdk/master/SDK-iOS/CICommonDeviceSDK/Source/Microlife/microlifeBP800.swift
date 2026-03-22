//
//  microlifeBP800.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/24/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class microlifebp800: CICommonDevice {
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
	
	internal var mDIS					: obs_device_information!
	internal var mCustomOTA				: ml800OTAService!
	internal var mCustomCMD				: ml800CmdService!
	
	internal var mState					: state = .idle
	
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override var scan_service		: CBUUID {
		return ml800CmdService.scan_service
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
				 ml800CmdService.scan_service,
				 ml800OTAService.scan_service ]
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
			default: break
			}
		}
		else if (service.uppercased() == ml800CmdService.scan_service.uuidString.uppercased()) {
			uuids.append(contentsOf: ml800CmdService.discover_characteristics())
		}
		else if (service.uppercased() == ml800OTAService.scan_service.uuidString.uppercased()) {
			uuids.append(contentsOf: ml800OTAService.discover_characteristics())
		}

		return (uuids)
	}

	internal func mCheckConfigured() {
		if (mDIS.isConfigured() && mCustomOTA.isConfigured() && mCustomCMD.isConfigured()) {
			self.oktoDisconnect?(false)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		mDIS					= obs_device_information()
		mCustomOTA				= ml800OTAService()
		mCustomCMD				= ml800CmdService()
		mState					= .idle

		super.init()

		mDIS.allConfigured			= { self.mCheckConfigured() }
		mCustomOTA.allConfigured	= { self.mCheckConfigured() }
		mCustomCMD.allConfigured	= { self.mCheckConfigured() }
		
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
		
		if (mState == .pair_configure) {
			DispatchQueue.main.async { self.progress?(.configuring) }
		}
		
		for characteristic in characteristics {
			if      obs_device_information.hit(characteristic) { mDIS.didDiscoverCharacteristic(characteristic) }
			else if ml800CmdService.hit(characteristic) { mCustomCMD.didDiscoverCharacteristic(characteristic) }
			else if ml800OTAService.hit(characteristic) { mCustomOTA.didDiscoverCharacteristic(characteristic) }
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
		if      obs_device_information.hit(characteristic) { mDIS.didWriteValue(characteristic) }
		else if ml800CmdService.hit(characteristic) { mCustomCMD.didWriteValue(characteristic) }
		else if ml800OTAService.hit(characteristic) { mCustomOTA.didWriteValue(characteristic) }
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
		
		mDIS?.didConnect(peripheral, pairing: (mState == .pair_start))
		mCustomCMD?.didConnect(peripheral, pairing: (mState == .pair_start))
		mCustomOTA?.didConnect(peripheral, pairing: (mState == .pair_start))

		switch (mState) {
		case .pair_start		:
			self.progress?(.configuring)
			self.mState = .pair_configure
		case .pair_cancelled	: break
		case .measure_start		:
			self.progress?(.configuring)
			self.mState = .measure_configure
		case .measure_cancelled	: break
		default:
			log.e ("Nothing to report for state '\(mState)' on connection")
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
		
		mDIS?.didDisconnect()
		mCustomCMD?.didDisconnect()
		mCustomOTA?.didDisconnect()
		
		switch (mState) {
		case .idle:					break
		case .pair_start,
			 .pair_configure:
			self.pairingFailure?(.initializationError)
		case .pair_complete:
			var custom				= [ String : String ]()
			custom["identifier"]	= pIdentifier

			pAttributes				= [ String : [ String : String ] ]()
			pAttributes[CIAttributeKeys.device_information_service.rawValue]	= mDIS.getAttributes()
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
			
		case .pair_cancelled:	self.pairingFailure?(.cancelled)
		case .measure_start,
			 .measure_configure:
			self.measurementFailure?(.noMeasurement)
		case .measure_measure:
			if let bps_measurements = mCustomCMD?.getMeasurements() {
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
		if let _ = characteristic.value {
			if      obs_device_information.hit(characteristic) { mDIS.didUpdateValue(characteristic) }
			else if ml800OTAService.hit(characteristic) { mCustomOTA.didUpdateValue(characteristic) }
			else if ml800CmdService.hit(characteristic) {
				switch (mState) {
				case .pair_configure		: mState = .pair_complete
				case .pair_complete			: break
				case .measure_configure		: mState = .measure_measure
				case .measure_measure		: break
				default: log.e ("Do not know what to do in this state: '\(mState)'")
				}
				
				mCustomCMD.didUpdateValue(characteristic) }
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
		else {
			log.e ("\(characteristic.prettyID()): No data")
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
		if let error = error {
			log.e ("'\(characteristic.prettyID())': \(error.localizedDescription)")
		}
		else {
			if      obs_device_information.hit(characteristic) { mDIS.didUpdateNotificationState(characteristic) }
			else if ml800OTAService.hit(characteristic) { mCustomOTA.didUpdateNotificationState(characteristic) }
			else if ml800CmdService.hit(characteristic) { mCustomCMD.didUpdateNotificationState(characteristic) }
			else {
				log.e ("Unknown: \(characteristic.prettyID())")
			}
		}
	}

}
