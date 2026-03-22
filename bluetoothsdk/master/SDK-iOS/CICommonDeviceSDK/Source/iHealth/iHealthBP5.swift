//
//  iHealthBP5.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 4/7/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class iHealthBP5: CICommonDevice {
	
	#if !targetEnvironment(simulator)
	var deviceType			= HealthDeviceType._BP5
	var displayUnit			= CIWeightUnits.kg
	
	internal enum state {
		case idle
		case pair_start
		case pair_cancelled
		case measure_start
		case measure_measure
		case measure_cancelled
	}
	
	internal var mState			: state = .idle
	internal var mMeasurements	: [[ String : String ]]	= [[String : String]]()
	internal var _scanTimer		: Timer?

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override init() {
		mState	= .idle
		mMeasurements	= [[ String : String ]]()

		super.init()

		ScanDeviceController.commandGetInstance()
		
		NotificationCenter.default.addObserver(self, selector: #selector(mConnected(_:)), name: NSNotification.Name(rawValue: BP5ConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDisconnected(_:)), name: NSNotification.Name(rawValue: BP5DisConnectNoti), object: nil)
		BP5Controller.share()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override func pair() {
		pAttributes	= [ String : [ String : String ]]()
		mState	= .pair_start
		progress?(.searching)
		log.v ("Starting pairing...")
				
		ScanDeviceController.commandGetInstance()?.commandScanDeviceType(self.deviceType)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, uom: CIUoM) {
		
		log.v ("Starting Measurement: \(attributes)...")
		
		if let jsonData = attributes.data(using: .utf8) {
			do {
				pAttributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
				mState = .measure_start
				progress?(.searching)
				ScanDeviceController.commandGetInstance()?.commandScanDeviceType(deviceType)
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
		case .pair_start,
			 .pair_cancelled:
			ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
			mRemoveObservers()
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .measure_start,
			 .measure_measure,
			 .measure_cancelled:
			ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
			mRemoveObservers()
			self.measurementFailure?(.cancelled)
			mState = .idle
		}
	}


	// MARK: Notification Center callbacks
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	internal func mRemoveObservers() {
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: BP5ConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: BP5DisConnectNoti), object: nil)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	@objc internal func mConnected(_ notification:Notification) {
		log.v ("State = \(mState)")
		self.progress?(.connecting)
		
		if let dic = notification.userInfo {
			log.v ("User information: \(dic)")
			
			let allDevices = BP5Controller.share()?.getAllCurrentBP5Instace() as? [BP5]
			if let allDevices = allDevices {
				log.v ("Found devices: Count = \(allDevices.count)")
				for thisDevice in allDevices {
					log.v ("Found a device: \(thisDevice.serialNumber)")
					if let _ = thisDevice.serialNumber {
						if (mState == .pair_start) {
							
							var custom	= [ String : String ]()

							let keys = Array(dic.keys)
							for thisKey in keys {
								if let stringKey = thisKey as? String {
									if let thisValue = dic[thisKey] as? String {
										custom[stringKey]	= thisValue
									}
								}
							}
							
							var attributes	= [ String : [ String : String ] ]()
							attributes[CIAttributeKeys.custom.rawValue] = custom
							
							mState = .idle
							progress?(.idle)
							
							do {
								let jsonAttributes	= try JSONEncoder().encode(attributes)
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
						else if (mState == .measure_start) {
							self.progress?(.measuring)
							self.mState = .measure_measure

							thisDevice.commandStartMeasure(zeroingState: { (isComplete) in
								log.v ("commandStartMeasure (zeroingState) - isComplete? \(isComplete)");
							}, pressure: { (pressureArray) in
								if let pressureArray = pressureArray {
									log.v ("commandStartMeasure (pressure) - \(pressureArray)")
								}
								else {
									log.v ("commandStartMeasure (pressure) - no data");
								}
							}, waveletWithHeartbeat: { (waveletArray) in
								if let waveletArray = waveletArray {
									log.v ("commandStartMeasure (waveletWithHeartbeat) - \(waveletArray)")
								}
								else {
									log.v ("commandStartMeasure (waveletWithHeartbeat) - no data");
								}
							}, waveletWithoutHeartbeat: { (waveletArray) in
								if let waveletArray = waveletArray {
									log.v ("commandStartMeasure (waveletWithoutHeartbeat) - \(waveletArray)")
								}
								else {
									log.v ("commandStartMeasure (waveletWithoutHeartbeat) - no data");
								}
							}, result: { (resultDic) in
								//[AnyHashable("time"): 2020-04-30 16:43:01 +0000, AnyHashable("sys"): 146, AnyHashable("heartRate"): 91, AnyHashable("hsdValue"): 0, AnyHashable("dataID"): 7c62d6fc7e79c1a808b4e0a59a257550, AnyHashable("irregular"): 0, AnyHashable("dia"): 87]
								if let resultDic = resultDic {
									if (self.mState == .measure_measure) {
										log.v ("commandStartMeasure (result) - \(resultDic)")
										var measurement	= [ String : String]()
										measurement[CIKeys.type.rawValue]	= CIMeasurementType.bloodpressure.name
										
										if let systolic = resultDic["sys"] {
											measurement[CIKeys.systolic.rawValue] = String(format: "%d", systolic as! Int)
										}
										
										if let diastolic = resultDic["dia"] {
											measurement[CIKeys.diastolic.rawValue]	= String(format: "%d", diastolic as! Int)
										}
										
										if let dataID = resultDic["dataID"] {
											measurement["dataID"]	= dataID as! String
										}
										
										if let arrythmia = resultDic["irregular"] {
											if (arrythmia as! Int == 0) {
												measurement["arrythmia"]	= "false"
											}
											else {
												measurement["arrythmia"]	= "true"
											}
										}
										
										if let heartRate = resultDic["heartRate"] {
											measurement[CIKeys.heart_rate.rawValue]	= String(format: "%d", heartRate as! Int)
										}
										
										measurement[CIKeys.epoch.rawValue]	= String(format: "%0.0f", Date().timeIntervalSince1970)
										self.mMeasurements.append(measurement)
										
										do {
											let jsonMeasurement	= try JSONEncoder().encode(self.mMeasurements)
											if let jsonMeasurementString = String(data: jsonMeasurement, encoding: .utf8) {
												self.measurementSuccess?(jsonMeasurementString, true)
											}
											else {
												self.measurementFailure?(.peripheralTokenUnreadable)
											}
										}
										catch {
											self.measurementFailure?(.peripheralTokenUnreadable)
										}
										
										self.progress?(.idle)
										self.mState = .idle
									}
								}
								else {
									log.v ("commandStartMeasure (result) - no data")
								}
							}) { (error) in
								log.e ("commandStartMeasure (error) - \(error)")
								self.measurementFailure?(.noMeasurement)
								self.progress?(.idle)
								self.mState = .idle
							}
						}
					}
				}
			}
		}
		else {
			log.v ("No user information")
			if (mState == .pair_start) {
				mState = .idle
				self.progress?(.idle)
				self.pairingFailure?(.initializationError)
			}
		}
		
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	@objc internal func mDisconnected(_ notification:Notification) {
		self.mRemoveObservers()

		if let dic = notification.userInfo {
			log.v ("\(dic)")
			switch (mState) {
			case .idle: break
			case .pair_start: self.pairingFailure?(.initializationError)
			case .pair_cancelled: self.pairingFailure?(.cancelled)
			case .measure_start: self.measurementFailure?(.initializationError)
			case .measure_measure:
				if (self.mMeasurements.count != 0) {
					do {
						let jsonMeasurement	= try JSONEncoder().encode(self.mMeasurements)
						if let jsonMeasurementString = String(data: jsonMeasurement, encoding: .utf8) {
							self.measurementSuccess?(jsonMeasurementString, true)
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
			case .measure_cancelled:
				self.measurementFailure?(.cancelled)
			}
		}
		else {
			log.v ("(no notification information)")
			switch (mState) {
			case .idle: break
			case .pair_start		: self.pairingFailure?(.bluetoothCommunicationError)
			case .pair_cancelled	: self.pairingFailure?(.cancelled)
			case .measure_start,
				 .measure_measure	: self.measurementFailure?(.bluetoothCommunicationError)
			case .measure_cancelled	: self.measurementFailure?(.cancelled)
			}
		}
	}
	#endif

}
