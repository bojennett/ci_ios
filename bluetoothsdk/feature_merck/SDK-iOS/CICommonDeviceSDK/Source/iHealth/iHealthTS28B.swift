//
//  iHealthTS28B.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 3/16/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class iHealthTS28B: NSObject {
	
	#if !targetEnvironment(simulator)
	var deviceType			= HealthDeviceType._TS28B
	#endif
	
	internal enum state {
		case idle
		case pair_start
		case pair_discovered
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_discovered
		case measure_measure
		case measure_complete
		case measure_cancelled
	}
	
	#if !targetEnvironment(simulator)
	internal var mController	: TS28BController!
	
	internal var mState			: state
	internal var mMeasurements	: [[ String : String ]]
	#endif
	
	var progress				: ((_ progressCode: CIProgressCode)->())?
	var pairingFailure			: ((_ errorCode: CIErrorCode)->())?
	var pairingSuccess			: ((_ attributes: String)->())?

	var measurementFailure		: ((_ errorCode: CIErrorCode)->())?
	var measurementSuccess		: ((_ measurements: String, _ finished: Bool)->())?

	var oktoDisconnect			: ((_ cancelled: Bool)->())?
	
	#if !targetEnvironment(simulator)
	internal var _attributes	: [ String : [ String : String ]]!

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override init() {
		mState			= .idle
		
		mMeasurements	= [[ String : String ]]()

		super.init()

		mController = TS28BController.shared()
		mController.delegate	= self
	}
	#endif
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	func pair() {
		#if !targetEnvironment(simulator)
		_attributes	= [ String : [ String : String ]]()
		mState	= .pair_start
		progress?(.searching)
		mController.startScan()
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	func measure(_ attributes: String, uom: CIUoM) {
		#if !targetEnvironment(simulator)
		log.v ("\(attributes)")
		
		if let jsonData = attributes.data(using: .utf8) {
			do {
				_attributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
				mState = .measure_start
				progress?(.searching)
				mController.startScan()
			}
			catch {
				log.e ("Couldn't parse attributes")
				mState	= .idle
				progress?(.idle)
				measurementFailure?(.peripheralConfigError)
			}
		}
		else {
			log.e ("No attributes given")
			mState	= .idle
			progress?(.idle)
			measurementFailure?(.peripheralConfigError)
		}
		#endif
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func cancel() {
		#if !targetEnvironment(simulator)
		log.v ("Cancel called: Current state is: \(mState)")

		switch (mState) {
		case .idle: break
		case .pair_start:
			mController.stopScan()
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_discovered,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			self.oktoDisconnect?(true)
		case .measure_start:
			mController.stopScan()
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_discovered,
			 .measure_measure,
			 .measure_complete,
			 .measure_cancelled:
			mState = .measure_cancelled
			self.oktoDisconnect?(true)
		}
		#endif
	}
}

extension iHealthTS28B: TS28BControllerDelegate {
	
	#if !targetEnvironment(simulator)
	func controller(_ controller: TS28BController!, didDiscoverDevice device: TS28B!) {
		log.v ("didDiscoverDevice: \(String(describing: device))")
		if (mState == .pair_start) {
			progress?(.connecting)
			mState = .pair_discovered
			mController.connectDevice(device)
		}
		else if (mState == .pair_cancelled) {
			progress?(.idle)
			mState	= .idle
			pairingFailure?(.cancelled)
		}
		else if (mState == .measure_start) {
			progress?(.connecting)
			mState = .measure_discovered
			mController.connectDevice(device)
		}
		else if (mState == .measure_cancelled) {
			progress?(.idle)
			mState	= .idle
			measurementFailure?(.cancelled)
		}
		else {
			log.e ("Do not know what to do in this state: \(mState)")
		}
	}
	
	func controller(_ controller: TS28BController!, didDisconnectDevice device: TS28B!) {
		log.v ("didDisconnectDevice: \(String(describing: device))")
		
		switch (mState) {
		case .idle					: self.pairingFailure?(.initializationError)
		case .pair_start			: self.pairingFailure?(.initializationError)
		case .pair_discovered		: self.pairingFailure?(.initializationError)
		case .pair_complete			:
			do {
				let jsonAttributes	= try JSONEncoder().encode(_attributes)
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
		case .pair_cancelled		: self.pairingFailure?(.cancelled)
		case .measure_start			: self.measurementFailure?(.noMeasurement)
		case .measure_discovered	: self.measurementFailure?(.noMeasurement)
		case .measure_measure		: self.measurementFailure?(.noMeasurement)
		case .measure_complete		:
			if (mMeasurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(mMeasurements)
					if let jsonMeasurementString = String(data: jsonMeasurement, encoding: .utf8) {
						self.measurementSuccess?(jsonMeasurementString, true)
					}
					else {
						self.measurementFailure?(.noMeasurement)
					}
				}
				catch {
					self.measurementFailure?(.noMeasurement)
				}
			}
			else {
				self.measurementFailure?(.noMeasurement)
			}
		case .measure_cancelled		: self.measurementFailure?(.cancelled)
		}
		
		mState = .idle
	}
	
	func controller(_ controller: TS28BController!, didConnectFailDevice device: TS28B!) {
		log.v ("didConnectFailDevice: \(String(describing: device))")
		if (mState == .pair_discovered) {
			pairingFailure?(.initializationError)
		}
		else if (mState == .measure_discovered) {
			measurementFailure?(.initializationError)
		}
	}
	
	func controller(_ controller: TS28BController!, didConnectSuccessDevice device: TS28B!) {
		log.v  ("didConnectSuccessDevice: \(String(describing: device))")
		switch (mState) {
		case .pair_discovered:
			if let device = device {
				var deviceAttributes	= [ String : String ]()
				
				if let firmwareVersion = device.firmwareVersion {
					deviceAttributes["Firmware Version"]	= firmwareVersion
				}
				if let hardwareVersion = device.hardwareVersion {
					deviceAttributes["Hardware Version"]	= hardwareVersion
				}
				if let manufacturerName = device.manufacturerName {
					deviceAttributes["Manufacturer Name"]	= manufacturerName
				}
				if let modelNumber = device.modelNumber {
					deviceAttributes["Model Number"]	= modelNumber
				}
				if let serialNumber = device.serialNumber {
					deviceAttributes["Serial Number"]	= serialNumber
				}
				if let softwareVersion = device.softwareVersion {
					deviceAttributes["Software Version"]	= softwareVersion
				}
				if let systemID = device.systemID {
					deviceAttributes["System ID"]	= systemID
				}
				
				_attributes[CIAttributeKeys.custom.rawValue]	= deviceAttributes
			}
			
			mState = .pair_complete
			mController.disconnectDevice(device)
		case .pair_cancelled	: mController.disconnectDevice(device)
		case .measure_discovered:
			mState = .measure_measure
			progress?(.measuring)
		case .measure_cancelled	: mController.disconnectDevice(device)
		default:
			log.e ("didConnectSuccessDevice: Do not know what to do in this state: \(mState)")
		}
	}
	
	func controller(_ controller: TS28BController!, device: TS28B!, didUpdateTemperature value: Float, temperatureUnit unit: TemperatureUnit, measure date: Date!, measureLocation type: TemperatureType) {
		//log.v ("didUpdateTemperature: \(value) in \(unit) of \(type) @ \(String(describing: date))")
		
		if (mState == .measure_measure) {
			var measurement	= [ String : String ]()
			measurement[CIKeys.type.rawValue]							= CIMeasurementType.thermometer.name
			measurement[CIKeys.temperature.rawValue]					= String(format: "%0.1f", value)
			switch (unit) {
			case .C:			measurement[CIKeys.temp_units.rawValue]	= CITemperatureUnits.celsius.name
			case .F:			measurement[CIKeys.temp_units.rawValue]	= CITemperatureUnits.farenheit.name
			default:			measurement[CIKeys.temp_units.rawValue]	= CITemperatureUnits.unknown.name
			}
			switch (type) {
			case .armpit:		measurement[CIKeys.location.rawValue]	= "Armpit"
			case .body:			measurement[CIKeys.location.rawValue]	= "Body"
			case .ear:			measurement[CIKeys.location.rawValue]	= "Ear"
			case .finger:		measurement[CIKeys.location.rawValue]	= "Finger"
			case .gastroIntestinalTract:
								measurement[CIKeys.location.rawValue]	= "GastroIntestinalTract"
			case .mouth:		measurement[CIKeys.location.rawValue]	= "Mouth"
			case .rectum:		measurement[CIKeys.location.rawValue]	= "Rectum"
			case .toe:			measurement[CIKeys.location.rawValue]	= "Toe"
			case .tympanum:		measurement[CIKeys.location.rawValue]	= "Tympanum"
			default:			measurement[CIKeys.location.rawValue]	= "Unknown"
			}
			measurement[CIKeys.epoch.rawValue]							= String(format: "%0.0f", date.timeIntervalSince1970)
			
			mMeasurements.append(measurement)
			mState = .measure_complete
		}
		else {
			log.e ("Do not know what to do in this state: \(mState)")
		}
		
		mController.disconnectDevice(device)
	}
	#endif
}
