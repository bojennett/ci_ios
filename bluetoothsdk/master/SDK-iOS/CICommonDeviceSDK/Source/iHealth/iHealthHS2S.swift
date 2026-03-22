//
//  iHealthHS2S.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/17/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class iHealthHS2S: CICommonDevice {

	#if !targetEnvironment(simulator)
	var deviceType			= HealthDeviceType._HS2S
	internal var mUoM		= CIUoM.Kilogram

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
	internal var mMeasurements	: [[ String : String ]]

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

		NotificationCenter.default.addObserver(self, selector: #selector(mConnected(_:)), name: NSNotification.Name(rawValue: HS2SConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDisconnected(_:)), name: NSNotification.Name(rawValue: HS2SDisConnectNoti), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mDiscovered(_:)), name: NSNotification.Name(rawValue: HS2SDiscover), object: nil)
		NotificationCenter.default.addObserver(self, selector: #selector(mConnectFailed(_:)), name: NSNotification.Name(rawValue: HS2SConnectFailed), object: nil)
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
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, uom: CIUoM) {
		
		log.v ("Starting Measurement: \(attributes)")
		mUoM = uom
				
		if let jsonData = attributes.data(using: .utf8) {
			do {
				pAttributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
				mState = .measure_start
				progress?(.searching)
				ScanDeviceController.commandGetInstance()?.commandScanDeviceType(deviceType)
			}
			catch {
				log.v ("Couldn't parse attributes")
				mState	= .idle
				progress?(.idle)
				measurementFailure?(.peripheralConfigError)
			}
		}
		else {
			log.v ("No attributes given")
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
			let allDevices = HS2SController.shareIHHS().getAllCurrentHS2SInstace() as? [HS2S]
			log.e ("\(self.mState): allDevices: \(String(describing: allDevices))")
			if let all = allDevices {
				var found = false
				for thisDevice in all {
					mState = .pair_cancelled
					found = true
					thisDevice.commandDisconnectDevice()
				}
				
				if (found == false) {
					if (mState == .pair_discovered) {
						log.v ("Have discovered devices, but couldn't disconnect them while in discovery - just say done i guess?")
						ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
						mRemoveObservers()
						self.pairingFailure?(.cancelled)
						mState = .idle
					}
					else {
						log.v ("Have discovered devices, but couldn't disconnect them (strange).  Need to wait")
						mState = .pair_cancelled
					}
				}
			}
			else {
				if (mState == .pair_discovered) {
					log.v ("Don't have any discovered devices - just say done i guess?")
					ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
					mRemoveObservers()
					self.pairingFailure?(.cancelled)
					mState = .idle
				}
				else {
					log.v ("Don't have any discovered devices.  Need to wait")
					mState = .pair_cancelled
				}
			}
		case .measure_start:
			ScanDeviceController.commandGetInstance()?.commandStopScanDeviceType(deviceType)
			self.measurementFailure?(.cancelled)
			mState = .idle
		case .measure_discovered,
			 .measure_measure,
			 .measure_complete,
			 .measure_cancelled:
			let allDevices = HS2SController.shareIHHS().getAllCurrentHS2SInstace() as? [HS2S]
			log.e ("\(self.mState): allDevices: \(String(describing: allDevices))")
			if let all = allDevices {
				var found = false
				for thisDevice in all {
					log.v ("*** Cancel to Device ID: \(thisDevice.serialNumber)")
						
					mState = .measure_cancelled
					found = true
					thisDevice.commandDisconnectDevice()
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
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: HS2SConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: HS2SDisConnectNoti), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: HS2SDiscover), object: nil)
		NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: HS2SConnectFailed), object: nil)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mTakeMeasurement(_ device:HS2S) {
		let user			= HealthUser()
		user.hs2SUserID		= "iHealth123456786".data(using: .utf8)
		user.createTS		= Int(Date().timeIntervalSince1970) - 100
		user.weight			= 85
		user.age			= 20
		user.height			= 100
		user.sex			= UserSex_Male
		user.impedanceMark	= HS2SImpedanceMark_NO
		user.fitnessMark	= HS2SFitnessMark_NO

		device.commandStartMeasure(with: user) { unstableWeight in
			if let unstableWeight = unstableWeight {
				log.v ("unstableWeight: \(unstableWeight)")
			}
		} stableWeight: { stableWeight in
			if let stableWeight = stableWeight {
				log.v ("stableWeight: \(stableWeight)")
				var measurement = [ String : String ]()
				measurement[CIKeys.type.rawValue]			= CIMeasurementType.weight.name
				measurement[CIKeys.weight_units.rawValue]	= CIWeightUnits.kg.name
				measurement[CIKeys.weight_value.rawValue]	= stableWeight.stringValue
				measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", Date().timeIntervalSince1970)
				log.v ("Add measurement: \(measurement)")
				self.mMeasurements.append(measurement)
				
				self.mState = .measure_complete
				device.commandDisconnectDevice()
			}
		} weightAndBodyInfo: { weightAndBodyInfo in
			if let weightAndBodyInfo = weightAndBodyInfo {
				log.v ("weightAndBodyInfo \(weightAndBodyInfo)")
			}
		} disposeHS2SMeasureFinish: {
			log.v ("disposeHS2SMeasureFinish")
			device.commandDisconnectDevice()
		} diaposeErrorBlock: { error in
			//log.e ("error: \(error.rawValue)")
			device.commandDisconnectDevice()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mDeleteAnonymousHistory(_ device: HS2S) {
		device.commandDeleteAnonymousMemoryData { (result) in
			log.v ("\(result)")
			self.mState = .measure_complete
			device.commandDisconnectDevice()
		} diaposeErrorBlock: { (error) in
			log.e ("diaposeErrorBlock: \(error.rawValue)")
			device.commandDisconnectDevice()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mGetAnonymousHistory(_ device: HS2S) {
		device.commandGetAnonymousMemoryData { (values) in
			if let values = values {
				for thisValue in values {
					if let valueDict = thisValue as? [String: Any] {
						if let date = valueDict["HS2SMeasureTS"] as? Date, let weight = valueDict["HS2SWeigthResult"] as? Double {
							var measurement = [ String : String ]()
							measurement[CIKeys.type.rawValue]			= CIMeasurementType.weight.name
							measurement[CIKeys.weight_units.rawValue]	= CIWeightUnits.kg.name
							measurement[CIKeys.weight_value.rawValue]	= String(format: "%0.2f", weight)
							measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", date.timeIntervalSince1970)
							log.v ("Add measurement: \(measurement)")
							self.mMeasurements.append(measurement)
						}
						else {
							log.e ("Can't parse the measurement: \(valueDict)")
						}
					}
				}
			}
			
			self.mDeleteAnonymousHistory(device)
		} diaposeErrorBlock: { (error) in
			log.e ("diaposeErrorBlock: \(error.rawValue)")
			device.commandDisconnectDevice()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mSetUnitCommand(_ device: HS2S) {
		var unit = HSUnit_Kg
		switch (self.mUoM) {
		case .Kilogram:	unit	= HSUnit_Kg
		case .Pound:	unit	= HSUnit_LB
		default:		unit	= HSUnit_Kg
		}
						
		device.commandSetHS2SUnit(unit) { (status) in
			log.v ("commandUpdateUserInfo -> commandSetHS2SUnit: Result: \(status)")
//			self.mGetAnonymousHistory(device)
			self.mTakeMeasurement(device)		// Do the measurement live.  History's date is screwed up...
		} disposeErrorBlock: { (error) in
			log.e ("commandUpdateUserInfo -> commandSetHS2SUnit: diaposeErrorBlock: \(error.rawValue)")
			device.commandDisconnectDevice()
		}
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
				log.v ("No user information")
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
			
			let allDevices = HS2SController.shareIHHS().getAllCurrentHS2SInstace() as? [HS2S]
			log.v ("mConnected: \(self.mState) - allDevices: \(String(describing: allDevices))")
			if let all = allDevices {
				for thisDevice in all {
					log.v ("*** DeviceID: \(thisDevice.serialNumber) -> \(self.mState)")
					
					if (self.mState == .pair_discovered) {
						log.v ("Go ahead and disconnect")
						self.mState = .pair_complete
						thisDevice.commandDisconnectDevice()
					}
					else if (self.mState == .pair_cancelled) {
						log.v ("Cancelled - just disconnect")
						thisDevice.commandDisconnectDevice()
					}
					else if (self.mState == .measure_discovered) {
						if (identifier != "") {
							if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
								if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
									self.mState = .measure_measure
									self.mSetUnitCommand(thisDevice)
								}
							}
						}
					}
					else if (self.mState == .measure_cancelled) {
						if (identifier != "") {
							if let custom = self.pAttributes[CIAttributeKeys.custom.rawValue] {
								if ((identifier == custom["SerialNumber"]) || (identifier == custom["ID"])) {
									log.v ("Cancelled - just disconnect")
									thisDevice.commandDisconnectDevice()
								}
							}
						}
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
		log.v ("mDisconnected: \(String(describing: notification.userInfo))")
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
				case .measure_measure: self.measurementFailure?(.noMeasurement)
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
				log.v ("mDisconnected: (no notification information)")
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
				case .measure_cancelled: self.measurementFailure?(.cancelled)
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
		log.v ("mDiscovered: \(mState) - \(String(describing: notification.userInfo))")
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
		log.e ("")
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
