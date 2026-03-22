//
//  iHealthKN550BT.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 9/23/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class iHealthKN550BT: CICommonDevice {
	
	#if !targetEnvironment(simulator)
	var deviceType			= HealthDeviceType._KN550BT
	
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

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override init() {
		mState			= .idle
		
		super.init()

		NotificationCenter.default.addObserver(self, selector: #selector(mDiscovered(_:)), name: NSNotification.Name(rawValue: KN550BTDiscover), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mConnectFailed(_:)), name: NSNotification.Name(rawValue: KN550BTConnectFailed), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mConnected(_:)), name: NSNotification.Name(rawValue: KN550BTConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDisconnected(_:)), name: NSNotification.Name(rawValue: KN550BTDisConnectNoti), object: nil)

		KN550BTController.share()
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
				let allDevices = KN550BTController.share()?.getAllCurrentKN550BTInstace() as? [KN550BT]
				if let all = allDevices {
					var found = false
					for thisDevice in all {
						mState = .pair_cancelled
						found = true
						thisDevice.commandDisconnectDevice()
					}
					
					if (found == false) {
						log.v ("Have discovered devices, but couldn't disconnect them (strange).  Need to wait")
						mRemoveObservers()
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
			let allDevices = KN550BTController.share()?.getAllCurrentKN550BTInstace() as? [KN550BT]
			if let all = allDevices {
				var found = false
				for thisDevice in all {
					if let serialNumber = thisDevice.serialNumber {
						log.v ("*** Cancel to Serial Number: \(serialNumber)")
						
						mState = .measure_cancelled
						found = true
						thisDevice.commandDisconnectDevice()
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
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: KN550BTDiscover), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: KN550BTConnectFailed), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: KN550BTConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: KN550BTDisConnectNoti), object: nil)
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
			
			let allDevices = KN550BTController.share()?.getAllCurrentKN550BTInstace() as? [KN550BT]
			if let all = allDevices {
				for thisDevice in all {
					if let serialNumber = thisDevice.serialNumber {
						log.v ("*** Serial Number: \(serialNumber)")
						
						if (self.mState == .pair_discovered) {
							self.mState = .pair_complete
							thisDevice.commandFunction({ (data) in
								if let data = data {
									log.v ("\(data)")
								}
								else {
									log.e ("Data response is null")
								}
							}) { (error) in
								log.e ("Error: \(error)")
							}

							thisDevice.commandDisconnectDevice()
						}
						else if (self.mState == .pair_cancelled) {
							thisDevice.commandDisconnectDevice()
						}
						else if (self.mState == .measure_discovered) {
							if (identifier != "") {
								if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
									if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {

										self.mState = .measure_measure
										
										thisDevice.commandTransferMemoryData(totalCount:  { (count) in
											if let count = count {
												log.v ("TOTAL COUNT: \(count)")
											}
											else {
												log.e ("TOTAL COUNT not found")
											}
										}, progress: { (progress) in
											if let progress = progress {
												log.v ("PROGRESS: \(progress)")
												
												self.mState = .measure_complete
												thisDevice.commandDisconnectDevice()
											}
											else {
												log.e ("PROGRESS not found")
											}
										}, dataArray: { (array) in
											if let array = array {
												log.v ("GOT MEASUREMENTS")
												
												for thisEntry in array {

													var measurement = [ String : String ]()
													
													log.v ("\(thisEntry)")
													
													if let dic = thisEntry as? [ String : Any ] {
														let keys = Array(dic.keys)
														
														measurement[CIKeys.type.rawValue]		= CIMeasurementType.bloodpressure.name
														measurement[CIKeys.bp_units.rawValue]	= CIUoM.MillimetresOfMercury.name
														
														for thisKey in keys {
															
															if (thisKey == "dia") {
																measurement[CIKeys.diastolic.rawValue]	= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
															}
															
															if (thisKey == "sys") {
																measurement[CIKeys.systolic.rawValue]	= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
															}
															
															if (thisKey == "heartRate") {
																measurement[CIKeys.heart_rate.rawValue]	= String(format: "%d", ((dic[thisKey] as AnyObject).integerValue)!)
															}
															
															if (thisKey == "bodyMovement") {
																if ((dic[thisKey] as AnyObject).integerValue == 1) {
																	measurement["body_movement"] = "true"
																}
															}
															
															if (thisKey == "time") {
																if let date = dic[thisKey] as? Date {
																	let epoch = date.timeIntervalSince1970
																	measurement[CIKeys.epoch.rawValue] = String(format: "%0.0f", epoch)
																}
																else {
																	log.e ("Cannot get date as a date object to parse.  Not adding epoch")
																}
															}

														}
														
														log.v ("\(measurement)")
														
														self.pMeasurements.append(measurement)
													}
													else {
														log.e ("Cannot get entry infromation as a dictionary.  Not adding measurement")
													}
												}
											}
											else {
												log.e ("DID NOT GET ANY MEASUREMENTS")
											}
										}) { (error) in
											log.e ("ERROR: \(error)")
										}
									}
								}
							}
							
						}
						else if (self.mState == .measure_cancelled) {
							if (identifier != "") {
								if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
									if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
										thisDevice.commandDisconnectDevice()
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
					if (self.pMeasurements.count != 0) {
						do {
							let jsonMeasurement	= try JSONEncoder().encode(self.pMeasurements)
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
		DispatchQueue.main.async {
			log.v ("Current state: \(self.mState)")
			if ((self.mState == .pair_start) || (self.mState == .measure_start)) {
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
						if (self.mState == .pair_start) {
							self.progress?(.connecting)
							self.mState = .pair_discovered
							DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
								ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(self.deviceType)
								ConnectDeviceController.commandGetInstance()?.commandContectDevice(with: self.deviceType, andSerialNub: identifier)
							})
						}
						else if (self.mState == .measure_start) {
							if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
								if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
									self.progress?(.connecting)
									self.mState = .measure_discovered
									DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
										ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(self.deviceType)
										ConnectDeviceController.commandGetInstance()?.commandContectDevice(with: self.deviceType, andSerialNub: identifier)
									})
								}
							}
						}
						else {
							log.e ("Do not know what to do state '\(self.mState)'")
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
					}
				}
				else {
					log.e ("No notification object")
					if (self.mState == .pair_start) { self.pairingFailure?(.peripheralTokenUnreadable) }
					else if (self.mState == .measure_start) { self.measurementFailure?(.peripheralTokenUnreadable) }
					else {
						log.e ("Do not know what to do state '\(self.mState)'")
					}
					
					self.progress?(.idle)
					self.mState = .idle
				}
			}
			else if (self.mState == .pair_cancelled) {
				self.pairingFailure?(.cancelled)
				self.progress?(.idle)
				self.mState = .idle
			}
			else if (self.mState == .measure_cancelled) {
				self.measurementFailure?(.cancelled)
				self.progress?(.idle)
				self.mState = .idle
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
