//
//  iHealthPO3.swift
//  iHealthThingy
//
//  Created by Joseph A Bennett on 2/6/20.
//  Copyright © 2020 Joseph A Bennett. All rights reserved.
//

import Foundation

class iHealthPO3: CICommonDevice {
	
	#if !targetEnvironment(simulator)
	var deviceType			= HealthDeviceType._PO3
	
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
	
	internal var mState			: state
	internal var mMeasureCount	: Int
	internal var mMeasurements	: [[ String : String ]]
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override init() {
		mState			= .idle
		
		mMeasureCount	= 0
		mMeasurements	= [[ String : String ]]()

		super.init()

		NotificationCenter.default.addObserver(self, selector: #selector(mConnected(_:)), name: NSNotification.Name(rawValue: PO3ConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDisconnected(_:)), name: NSNotification.Name(rawValue: PO3DisConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDiscovered(_:)), name: NSNotification.Name(rawValue: PO3Discover), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mConnectFailed(_:)), name: NSNotification.Name(rawValue: PO3ConnectFailed), object: nil)

		PO3Controller.shareIHPO()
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
		ScanDeviceController.commandGetInstance()?.commandScanDeviceType(deviceType)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override func measure(_ attributes: String, uom: CIUoM) {
		log.v  ("\(attributes)")
		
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
		case .pair_start:
			ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
			mRemoveObservers()
			self.pairingFailure?(.cancelled)
			mState = .idle
		case .pair_discovered,
			 .pair_complete,
			 .pair_cancelled:
				let allDevices = PO3Controller.shareIHPO()?.getAllCurrentPO3Instace() as? [PO3]
				if let all = allDevices {
					var found = false
					for thisDevice in all {
						mState = .pair_cancelled
						found = true
						thisDevice.commandDisconnect({ (resetSuc) in
							log.v ("Successful disconnect!")
						}) { (errorID) in
							log.e ("Error: \(errorID)")
						}
					}
					
					if (found == false) {
						log.v ("Have discovered devices, but couldn't disconnect them (strange).  Need to wait")
						mState = .pair_cancelled
					}
				}
				else {
					log.v ("Don't have any discovered devices.  Need to wait")
					mState = .pair_cancelled
				}
		case .measure_start:
			ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
			mRemoveObservers()
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_discovered,
			 .measure_measure,
			 .measure_complete,
			 .measure_cancelled:
			let allDevices = PO3Controller.shareIHPO()?.getAllCurrentPO3Instace() as? [PO3]
			if let all = allDevices {
				var found = false
				for thisDevice in all {
					if let serialNumber = thisDevice.serialNumber {
						log.v ("*** Cancel to Serial Number: \(serialNumber)")
						
						mState = .measure_cancelled
						found = true
						thisDevice.commandDisconnect({ (resetSuc) in
							log.v ("Successful disconnect!")
						}) { (errorID) in
							log.e ("Error: \(errorID)")
						}
					}
				}
				
				if (found == false) {
					log.v ("Have discovered devices, but couldn't find a serial number (so don't know if it is me).  Need to wait")
					mState = .measure_cancelled
				}
			}
			else {
				log.v ("Don't have any discovered devices.  Need to wait")
				mState = .measure_cancelled
			}			
		}
	}

	
	// MARK: Notification Center callbacks
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mRemoveObservers() {
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: PO3ConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: PO3DisConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: PO3Discover), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: PO3ConnectFailed), object: nil)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	@objc internal func mConnected(_ notification:Notification) {
		log.v ("")
		
		DispatchQueue.main.async {
			if let dic = notification.userInfo {
				log.v ("\(dic)")
			}
			else {
				log.e ("No user information")
			}
			
			var identifier	= ""
			if let dic = notification.userInfo {
				if let serialNumber = dic["SerialNumber"] as? String {
					identifier	= serialNumber
				}
				else if let id = dic["ID"] as? String {
					identifier	= id
				}
			}
			
			let allDevices = PO3Controller.shareIHPO()?.getAllCurrentPO3Instace() as? [PO3]
			if let all = allDevices {
				for thisDevice in all {
					if let serialNumber = thisDevice.serialNumber {
						log.v ("*** Serial Number: \(serialNumber)")
						
						if (self.mState == .pair_discovered) {
							self.mState = .pair_complete
							thisDevice.commandDisconnect({ (resetSuc) in
								log.v ("Successful disconnect!")
							}) { (errorID) in
								log.e ("Error: \(errorID)")
							}
						}
						else if (self.mState == .pair_cancelled) {
							thisDevice.commandDisconnect({ (resetSuc) in
								log.v ("Successful disconnect!")
							}) { (errorID) in
								log.e ("Error: \(errorID)")
							}
						}
						else if (self.mState == .measure_discovered) {
							if (identifier != "") {
								if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
									if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {

										self.mMeasureCount = 0
										self.mState = .measure_measure
										thisDevice.commandStartMeasure({ (success) in
											log.v ("Measurement start success: \(success)")
										}, withMeasureData: { (dictionary) in
											if let dic = dictionary {
												log.v ("got withMeasureData")
												
												var measurement	= [ String : String ]()
												
												let keys = Array(dic.keys)
												for thisKey in keys {
													if let stringKey = thisKey as? String {
														if (stringKey == "spo2") {
															measurement[CIKeys.oxygen_saturation.rawValue]	= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
														}
														
														if (stringKey == "PI") {
															measurement[CIKeys.perfusion_index.rawValue]	= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
														}
														
														if (stringKey == "bpm") {
															measurement[CIKeys.heart_rate.rawValue]			= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
														}
													}
												}
												
												measurement[CIKeys.epoch.rawValue]	= String(format: "%0.0f", Date().timeIntervalSince1970)
												
												if (measurement[CIKeys.heart_rate.rawValue] != "0") {
													log.v ("\(self.mMeasureCount): \(measurement)")
													self.mMeasureCount = self.mMeasureCount + 1
													if (self.mMeasureCount == 10) {
														self.mMeasurements.removeAll()
														self.mMeasurements.append(measurement)
														self.mState = .measure_complete
														thisDevice.commandDisconnect({ (resetSuc) in
															log.v ("Successful disconnect!")
														}) { (errorID) in
															log.v ("Error: \(errorID)")
														}
													}
												}
											}
											else {
												log.e ("Woah - no measurement")
											}

										}, withFinishMeasure: { (finish) in
											log.v ("withFinishMeasure: \(finish)")
											self.mState = .measure_complete
											thisDevice.commandDisconnect({ (resetSuc) in
												log.v ("Successful disconnect!")
											}) { (errorID) in
												log.e ("Error: \(errorID)")
											}
										}) { (error) in
											log.e ("Error: \(error)")
											thisDevice.commandDisconnect({ (resetSuc) in
												log.v ("Successful disconnect!")
											}) { (errorID) in
												log.e ("Error: \(errorID)")
											}
										}
									}
								}
							}
							
						}
						else if (self.mState == .measure_cancelled) {
							if (identifier != "") {
								if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
									if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
										thisDevice.commandDisconnect({ (resetSuc) in
											log.v ("Successful disconnect!")
										}) { (errorID) in
											log.e ("Error: \(errorID)")
										}
									}
								}
							}
						}
						else {
							log.e ("Do not know what to do in this state: \(self.mState)")
						}
					}
					else {
						log.e ("Device has no serial number!")
					}
				}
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
		log.v ("")
		DispatchQueue.main.async {
			self.mRemoveObservers()
			
			if let dic = notification.userInfo {
				log.v ("\(dic)")
				switch (self.mState) {
				case .idle: break
				case .pair_start: self.pairingFailure?(.initializationError)
				case .pair_discovered: self.pairingFailure?(.initializationError)
				case .pair_complete:
					var custom	= [ String : String ]()

					let keys = Array(dic.keys)
					for thisKey in keys {
						if let stringKey = thisKey as? String {
							if let thisValue = dic[thisKey] as? String {
								custom[stringKey]		= thisValue
							}
						}
					}
					
					var attributes	= [ String : [ String : String ] ]()
					attributes[CIAttributeKeys.custom.rawValue] = custom
					
					self.progress?(.idle)
					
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
				case .pair_cancelled: self.pairingFailure?(.cancelled)
				case .measure_start: self.measurementFailure?(.initializationError)
				case .measure_discovered: self.measurementFailure?(.initializationError)
				case .measure_measure: self.measurementFailure?(.initializationError)
				case .measure_complete:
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
				case .measure_cancelled: self.measurementFailure?(.cancelled)
				}
			}
			else {
				log.e ("No notification information")
				switch (self.mState) {
				case .idle: break
				case .pair_start,
					 .pair_discovered,
					 .pair_complete: self.pairingFailure?(.bluetoothCommunicationError)
				case .pair_cancelled: self.pairingFailure?(.cancelled)
				case .measure_start,
					 .measure_discovered,
					 .measure_measure,
					 .measure_complete: self.measurementFailure?(.bluetoothCommunicationError)
				case .measure_cancelled: self.pairingFailure?(.cancelled)
				}
			}
			
			self.mState = .idle
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	@objc internal func mDiscovered(_ notification:Notification) {
		log.v ("Current state: \(mState)")
		if ((mState == .pair_start) || (mState == .measure_start)) {
			if let dic = notification.userInfo {
				
				log.v ("Discovered dictionary: \(dic)")
				
				var identifier	= ""
				if let serialNumber = dic["SerialNumber"] as? String {
					identifier	= serialNumber
				}
				else if let id = dic["ID"] as? String {
					identifier	= id
				}

				if (identifier != "") {
					if (mState == .pair_start) {
						progress?(.connecting)
						mState = .pair_discovered
						DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
							ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(self.deviceType)
							ConnectDeviceController.commandGetInstance()?.commandContectDevice(with: self.deviceType, andSerialNub: identifier)
						})
					}
					else if (mState == .measure_start) {
						if let custom = pAttributes[CIAttributeKeys.custom.rawValue] {
							if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
								progress?(.connecting)
								mState = .measure_discovered
								DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
									ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(self.deviceType)
									ConnectDeviceController.commandGetInstance()?.commandContectDevice(with: self.deviceType, andSerialNub: identifier)
								})
							}
						}
					}
					else {
						log.e ("Do not know what to do state '\(mState)'")
					}
				}
				else {
					log.e ("Cannot connect as no serial number or ID exists for this device.  Try stopping in a half-second and rescanning in half a second after that")
					DispatchQueue.main.async {
						DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
							ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(self.deviceType)
							DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {	// // Give some time to settle before re-scanning
								ScanDeviceController.commandGetInstance()?.commandScanDeviceType(self.deviceType)
							}
						}
					}

				//	if (mState == .pair_start) { self.pairingFailure?(.peripheralTokenUnreadable) }
				//	else if (mState == .measure_start) { self.measurementFailure?(.peripheralTokenUnreadable) }
				//	else {
				//		log.e ("Do not know what to do state '\(mState)'")
				//	}
				}
			}
			else {
				log.e ("No notification object")
				if (mState == .pair_start) { self.pairingFailure?(.peripheralTokenUnreadable) }
				else if (mState == .measure_start) { self.measurementFailure?(.peripheralTokenUnreadable) }
				else {
					log.e ("Do not know what to do state '\(mState)'")
				}
			}
		}
		else if (mState == .pair_cancelled) { self.pairingFailure?(.cancelled) }
		else if (mState == .measure_cancelled) { self.measurementFailure?(.cancelled) }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	@objc func mConnectFailed(_ notification:Notification) {
		log.e ("State = \(mState)")
		DispatchQueue.main.async {
			if (self.mState == .pair_discovered) { self.pairingFailure?(.peripheralTokenUnreadable) }
			else if (self.mState == .measure_discovered) { self.measurementFailure?(.peripheralTokenUnreadable) }
			else {
				log.e ("Do not know what to do state '\(self.mState)'")
			}
		}
	}
	#endif
}
