//
//  mirSpirobank.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/23/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import SpirobankSmartKit

class mirSpirobank: NSObject {
	
	var progress				: ((_ progressCode: CIProgressCode)->())?
	var pairingFailure			: ((_ errorCode: CIErrorCode)->())?
	var pairingSuccess			: ((_ attributes: String)->())?

	var measurementFailure		: ((_ errorCode: CIErrorCode)->())?
	var measurementSuccess		: ((_ measurements: String, _ finished: Bool)->())?

	internal enum state {
		case idle
		case pair_start
		case pair_connecting
		case pair_complete
		case pair_cancelled
		case measure_start
		case measure_connecting
		case measure_measure
		case measure_complete
		case measure_cancelled
	}

	internal var mMeasurements	: [[ String : String ]]
	internal var mAttributes	: [ String : [ String : String ]]
	
	internal var mState			: state

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//-------------------------------------------------------------------------------=
	override init() {
		mAttributes		= [ String : [ String : String ]]()
		mMeasurements	= [[ String : String ]]()
		mState			= .idle
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mStart() {
		SODeviceManager.shared().add(self)
		SODeviceManager.shared().setLogEnabled(false)
		
		if (SODeviceManager.shared().bluetoothState() == .poweredOn) {
			log.v ("Already powered on.  Start searching!")
			self.progress?(.searching)
			SODeviceManager.shared().startDiscovery()
		}
		else {
			SODeviceManager.shared().initBluetooth()
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pair() {
		mState	= .pair_start
		mStart()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func measure(_ attributes: String, uom: CIUoM) {
		do {
			if let jsonData = attributes.data(using: .utf8) {
				mAttributes	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
				mState	= .measure_start
				mStart()
			}
			else {
				self.measurementFailure?(.peripheralTokenUnreadable)
			}
		}
		catch {
			log.e ("\(error.localizedDescription)")
			self.measurementFailure?(.peripheralTokenUnreadable)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func cancel() {
		log.e ("Cancel called: Current state is: \(mState)")

		switch (mState) {
		case .idle: break
		case .pair_start,
			 .pair_connecting,
			 .pair_complete,
			 .pair_cancelled:
			mState = .pair_cancelled
			SODeviceManager.shared().disconnect()
		case .measure_start,
			 .measure_connecting,
			 .measure_measure,
			 .measure_complete,
			 .measure_cancelled:
			mState = .measure_cancelled
			SODeviceManager.shared().disconnect()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCleanup() {
		SODeviceManager.shared().remove(self)
		
		mState = .idle
		self.progress?(.idle)
	}

}

extension mirSpirobank: SODeviceManagerDelegate {
	
	func deviceManager(_ deviceManager: SODeviceManager!, didUpdateBluetoothWith state: CBCentralManagerState) {
		log.v ("deviceManager:didUpdateBluetoothWith state: \(state.rawValue)")

		if (state == .poweredOn) {
			log.v ("deviceManager:didUpdateBluetoothWith:Powered on. Start searching")
			self.progress?(.searching)
			SODeviceManager.shared().startDiscovery()
		}
	}
	
	func deviceManager(_ deviceManager: SODeviceManager!, didDiscoverDeviceWith deviceInfo: SODeviceInfo!) {
		if let device = deviceInfo, let id = device.deviceID, let name = device.name {
			log.v ("deviceManager:didDiscoverDeviceWith: \(id), \(name) in '\(mState)'")
			
			switch (mState) {
			case .pair_start:
				self.progress?(.connecting)
				mState = .pair_connecting
				SODeviceManager.shared().stopDiscovery()
				SODeviceManager.shared().connect(id)
			case .measure_start:
				if let custom = mAttributes[CIAttributeKeys.custom.rawValue], let deviceID = custom["deviceID"] {
					if (id == deviceID) {
						self.progress?(.connecting)
						mState = .measure_connecting
						SODeviceManager.shared().stopDiscovery()
						SODeviceManager.shared().connect(id)
					}
					else {
						log.v ("deviceManager:didDiscoverDeviceWith - non-matching device (\(id) != \(deviceID)) => keep searching")
					}
				}
				else {
					log.e ("deviceManager:didDiscoverDeviceWith - bad attributes.  Not sure how i could get here")
					SODeviceManager.shared().stopDiscovery()
					self.measurementFailure?(.peripheralTokenUnreadable)
					mCleanup()
				}
			case .measure_measure:
				SODeviceManager.shared().stopDiscovery()
				mCleanup()
				self.pairingFailure?(.cancelled)
			default: log.e ("deviceManager:didDiscoverDeviceWith - do not know what to do in '\(mState)'")
			}
		}
		else {
			log.e ("deviceManager:didDiscoverDeviceWith (deviceInfo is null!)")
		}
	}
	
	func deviceManager(_ deviceManager: SODeviceManager!, didConnect device: SODevice!) {
		if let info = device.deviceInfo, let id = info.deviceID {
			
			switch (mState) {
			case .pair_connecting	:
				log.v ("deviceManager:didConnect: \(id) in '\(mState)'")
				var deviceAttributes	= [ String : String ]()
				
				if let deviceID = info.deviceID { deviceAttributes["deviceID"]	= deviceID }
				if let name = info.name { deviceAttributes["name"]	= name }
				if let serialNumber = info.serialNumber { deviceAttributes["serialNumber"]	= serialNumber }
				if let bootID = info.bootID { deviceAttributes["bootID"]	= bootID }
				
				mAttributes[CIAttributeKeys.custom.rawValue]	= deviceAttributes

				mState = .pair_complete
				self.progress?(.configuring)
				SODeviceManager.shared().disconnect()
			case .pair_cancelled	: SODeviceManager.shared().disconnect()
			case .measure_connecting:
				log.v ("didConnect: \(id) in '\(mState)")
				device.add(self)
				
				self.progress?(.measuring)
				mState = .measure_measure
				device.startTest(with: TestFVCPlus)
			case .measure_cancelled	: SODeviceManager.shared().disconnect()
			default					: log.e ("deviceManager:didConnect: do not know what to to in '\(mState)'")
			}
		}
		else {
			log.e ("deviceManager:didConnect: no device")
		}
	}
	
	func deviceManager(_ deviceManager: SODeviceManager!, didDisconnectDevice device: SODevice!) {
		log.v ("deviceManager:didDisconnectDevice '\(mState)'")
		
		switch (mState) {
		case .idle:	break
		case .pair_start,
			 .pair_connecting:		self.pairingFailure?(.initializationError)
		case .pair_complete:
			do {
				let jsonAttributes	= try JSONEncoder().encode(mAttributes)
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
		case .pair_cancelled:		self.pairingFailure?(.cancelled)
		case .measure_start,
			 .measure_connecting,
			 .measure_measure:		self.measurementFailure?(.noMeasurement)
		case .measure_complete:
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
		case .measure_cancelled:	self.measurementFailure?(.cancelled)
		}

		device.remove(self)
		mCleanup()
	}
	
	func deviceManager(_ deviceManager: SODeviceManager!, didFailToConnectDeviceWith deviceInfo: SODeviceInfo!) {
		log.v ("deviceManager:didFailToConnectDeviceWith in '\(mState)'")

		switch (mState) {
		case .idle				: log.e ("didFailToConnectDeviceWith: do not know what to to in '\(mState)'")
		case .pair_start,
			 .pair_connecting,
			 .pair_complete		: self.pairingFailure?(.initializationError)
		case .pair_cancelled	: self.pairingFailure?(.cancelled)
		case .measure_start		: self.measurementFailure?(.initializationError)
		case .measure_measure,
			 .measure_connecting,
			 .measure_complete	: self.measurementFailure?(.noMeasurement)
		case .measure_cancelled	: self.measurementFailure?(.cancelled)
		}
		
		mCleanup()
	}
}

extension mirSpirobank: SODeviceDelegate {
	
	func soDevice(_ soDevice: SODevice!, didUpdateFlowTimeMonitoringValue value: Int32) {
		log.v ("soDevice:didUpdateFlowTimeMonitoringValue")
	}
	
	func soDevice(_ soDevice: SODevice!, didUpdateVcVolumeTimePoint vcVtPoint: volumeTimePoint!, isFirstPackage: Bool) {
		log.v ("soDevice:didUpdateVcVolumeTimePoint")
	}
	
	func soDevice(_ soDevice: SODevice!, didUPdateResults results: SOResults!) {
		log.v ("soDevice:didUPdateResults")
				
		log.v ("PEF:     \(results.pef_cLs) cL/s")
		log.v ("FEV:     \(results.fev1_cL) cL")
		log.v ("FCV:     \(results.fvc_cL) cL")
		log.v ("FEV6:    \(results.fev6_cL) cL")
		log.v ("FEF2575: \(results.fef2575_cLs) cL/s")
		log.v ("timePef: \(results.pefTime_ms)")
		log.v ("VEXT:    \(results.eVol_mL) mL")
		
		var measurement = [ String : String ]()

		measurement["PEF"]			= "\(results.pef_cLs)"
		measurement["FEV"]			= "\(results.fev1_cL)"
		measurement["FVC"]			= "\(results.fvc_cL)"
		measurement["FEV6"]			= "\(results.fev6_cL)"
		measurement["FEF2575"]		= "\(results.fef2575_cLs)"
		measurement["timePef"]		= "\(results.pefTime_ms)"
		measurement["VEXT"]			= "\(results.eVol_mL)"

		measurement["PEF unit"]		= "cL/s"
		measurement["FEV unit"]		= "cL"
		measurement["FCV unit"]		= "cL"
		measurement["FEV6 unit"]	= "cL"
		measurement["FEF2575 unit"]	= "cL/s"
		measurement["timePef unit"]	= "ms"
		measurement["VEXT unit"]	= "mL"
		
		measurement[CIKeys.type.rawValue]	= CIMeasurementType.spirometer.name
		measurement[CIKeys.epoch.rawValue]	= String(format: "%0.0f", Date().timeIntervalSince1970)
		
		mMeasurements.append(measurement)

		mState = .measure_complete

		soDevice.stopTest()
	}
	
	func soDeviceDidRestartTest(_ soDevice: SODevice!) {
		log.v ("soDeviceDidRestartTest - ignore")
	}
	
	func soDeviceDidStartTest(_ soDevice: SODevice!) {
		log.v ("soDeviceDidStartTest")
		mState = .measure_measure
	}
	
	func soDeviceDidStopTest(_ soDevice: SODevice!) {
		log.v ("soDeviceDidStopTest")
		//soDevice.remove(self)
		//SODeviceManager.shared().disconnect()
	}
	
	func soDevice(_ soDevice: SODevice!, didUpdateLastCommandStatus isSucceded: Bool) {
		log.v ("soDevice:didUpdateLastCommandStatus")
	}
	
	func soDevice(_ soDevice: SODevice!, didReceiveSoftwareUpdateProgress progress: UInt, with status: UpdateStatus, error description: String!) {
		log.v ("soDevice:didReceiveSoftwareUpdateProgress")
	}
	
	func soDevice(_ soDevice: SODevice!, didUPdateFvcPlusResults results: SOResultsFvcPlus!) {
		log.v ("soDevice:didUPdateFvcPlusResults")
		
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fef2575_Ls \(results.fef2575_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fef25_Ls \(results.fef25_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fef50_Ls \(results.fef50_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fef7585_Ls \(results.fef7585_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fef75_Ls \(results.fef75_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fet_s \(results.fet_cs) cs")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev05perc \(results.fev05_fvc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev05_L \(results.fev05_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev075perc \(results.fev075_fvc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev075_L \(results.fev075_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev1perc \(results.fev1_fvc_pcnt) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev1_L \(results.fev1_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev2perc \(results.fev2_fvc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev2 \(results.fev2_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev3perc \(results.fev3_fvc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev3_L \(results.fev3_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev6perc \(results.fev6_fvc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fev6_L \(results.fev6_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fif25_Ls \(results.fif25_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fif50_Ls \(results.fif50_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fif75_Ls \(results.fif75_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fiv1perc \(results.fiv1_fivc_perc) %")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fiv1_L \(results.fiv1_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fivc_L \(results.fivc_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): fvc_L \(results.fvc_L) L")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): pef_Ls: \(results.pef_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): pif_Ls \(results.pif_Ls) L/s")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): timeToPef_s \(results.pefTime_ms) ms")
		log.v ("resultsUpdated (didUPdateFvcPlusResults): qualityCode \(results.qualityCode)")

		var measurement = [ String : String ]()

		measurement["qualityMessage"]		= "\(results.qualityCode)"
		measurement["fef2575_Ls"] 			= "\(results.fef2575_Ls)"
		measurement["fef25_Ls"] 			= "\(results.fef25_Ls)"
		measurement["fef50_Ls"] 			= "\(results.fef50_Ls)"
		measurement["fef7585_Ls"] 			= "\(results.fef7585_Ls)"
		measurement["fef75_Ls"] 			= "\(results.fef75_Ls)"
		measurement["fet_s"] 				= "\(results.fet_cs)"
		measurement["fev05perc"] 			= "\(results.fev05_fvc_perc)"
		measurement["fev05_L"] 				= "\(results.fev05_L)"
		measurement["fev075perc"] 			= "\(results.fev075_fvc_perc)"
		measurement["fev075_L"] 			= "\(results.fev075_L)"
		measurement["fev1perc"] 			= "\(results.fev1_fvc_pcnt)"
		measurement["fev1_L"] 				= "\(results.fev1_L)"
		measurement["fev2perc"] 			= "\(results.fev2_fvc_perc)"
		measurement["fev2_L"] 				= "\(results.fev2_L)"
		measurement["fev3perc"] 			= "\(results.fev3_fvc_perc)"
		measurement["fev3_L"] 				= "\(results.fev3_L)"
		measurement["fev6perc"] 			= "\(results.fev6_fvc_perc)"
		measurement["fev6_L"] 				= "\(results.fev6_L)"
		measurement["fif25_Ls"] 			= "\(results.fif25_Ls)"
		measurement["fif50_Ls"] 			= "\(results.fif50_Ls)"
		measurement["fif75_Ls"] 			= "\(results.fif75_Ls)"
		measurement["fiv1perc"] 			= "\(results.fiv1_fivc_perc)"
		measurement["fiv1_L"] 				= "\(results.fiv1_L)"
		measurement["fivc_L"] 				= "\(results.fivc_L)"
		measurement["fvc_L"] 				= "\(results.fvc_L)"
		measurement["pef_Ls"] 				= "\(results.pef_Ls)"
		measurement["pif_Ls"] 				= "\(results.pif_Ls)"
		measurement["timeToPef_s"] 			= "\(results.pefTime_ms)"

		measurement["fef2575_Ls Units"]		= "L/s"
		measurement["fef25_Ls Units"]		= "L/s"
		measurement["fef50_Ls Units"]		= "L/s"
		measurement["fef7585_Ls Units"]		= "L/s"
		measurement["fef75_Ls Units"]		= "L/s"
		measurement["fet_s Units"]			= "cs"
		measurement["fev05perc Units"]		= "%"
		measurement["fev05_L Units"]		= "L"
		measurement["fev075perc Units"]		= "%"
		measurement["fev075_L Units"]		= "L"
		measurement["fev1perc Units"]		= "%"
		measurement["fev1_L Units"]			= "L"
		measurement["fev2perc Units"]		= "%"
		measurement["fev2_L Units"]			= "L"
		measurement["fev3perc Units"]		= "%"
		measurement["fev3_L Units"]			= "L"
		measurement["fev6perc Units"]		= "%"
		measurement["fev6_L Units"]			= "L"
		measurement["fif25_Ls Units"]		= "L/s"
		measurement["fif50_Ls Units"]		= "L/s"
		measurement["fif75_Ls Units"]		= "L/s"
		measurement["fiv1perc Units"]		= "%"
		measurement["fiv1_L Units"]			= "L"
		measurement["fivc_L Units"]			= "L"
		measurement["fvc_L Units"]			= "L"
		measurement["pef_Ls Units"]			= "L/s"
		measurement["pif_Ls Units"]			= "L/s"
		measurement["timeToPef_s Units"]	= "ms"

		measurement[CIKeys.type.rawValue]	= CIMeasurementType.spirometer.name
		measurement[CIKeys.epoch.rawValue]	= String(format: "%0.0f", Date().timeIntervalSince1970)
		
		mMeasurements.append(measurement)

		mState = .measure_complete

		soDevice.remove(self)
		SODeviceManager.shared().disconnect()
	}
	
	func soDevice(_ soDevice: SODevice!, didUPdateVcResults results: SOResultsVc!) {
		log.v ("soDevice:didUPdateVcResults")
	}
}
