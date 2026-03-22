//
//  deviceProperties.swift
//  CIbtsdktest
//
//  Created by Joseph A. Bennett on 12/2/22.
//  Copyright © 2022 CareInnovations. All rights reserved.
//

import Foundation
import biocorp_btsdk

class deviceProperties: ObservableObject {
	@Published var id				: String = ""
	@Published var deviceInfo		: String = ""
	@Published var attributes		: String = ""
	@Published var indexes			: String = ""
	
	@Published var deviceInfoStruct	: bcsdDeviceInformation?
	@Published var attributesStruct	: bcsdAttributes?
	@Published var indexesStruct	: bcsdIndexes?
	
	@Published var injections		: [ bcsdRawDatum ]?
	@Published var errors			: [ bcsdRawDatum ]?
	@Published var traces			: [ bcsdRawDatum ]?

	internal var prefs				= Preferences()

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseDeviceInfo(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.deviceInfoStruct	= try JSONDecoder().decode(bcsdDeviceInformation.self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseAttributes(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.attributesStruct	= try JSONDecoder().decode(bcsdAttributes.self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseIndexes(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.indexesStruct	= try JSONDecoder().decode(bcsdIndexes.self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseInjections(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.injections	= try JSONDecoder().decode([ bcsdRawDatum ].self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseErrors(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.errors	= try JSONDecoder().decode([ bcsdRawDatum ].self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mParseTraces(_ jsonString: String) {
		do {
			if let jsonData = jsonString.data(using: .utf8) {
				self.traces	= try JSONDecoder().decode([ bcsdRawDatum ].self, from: jsonData)
			}
		}
		catch {
			log?.e ("\(error.localizedDescription)")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init(_ id: String) {
		self.id					= ""
		self.deviceInfo			= ""
		self.attributes			= ""
		self.indexes			= ""

		if let device = prefs.getDevice(id) {
			self.id				= device["id"]!
			self.deviceInfo		= device["deviceInfo"]!
			self.attributes 	= device["attributes"]!
			self.indexes		= device["indexes"]!
			
			//self.mParseInjections(device["injections"]!)
			//self.mParseErrors(device["errors"]!)
			//self.mParseTraces(device["traces"]!)
		}
		
		self.mParseDeviceInfo(deviceInfo)
		self.mParseAttributes(attributes)
		self.mParseIndexes(indexes)
		
		gblSDK?.indexes = { uid, indexes in
			//log?.v ("indexes - '\(uid)': Indexes: \(indexes)")
			
			self.prefs.updateDeviceIndexes(uid, indexes)
			
			self.indexes	= indexes
			self.mParseIndexes(indexes)
		}
		
		gblSDK?.ready = { ready in
			/*
			gblBTOK = ready
			
			if (gblBTOK == false) {
				self.noActionAlert("Bluetooth not ready", message: "Bluetooth must be enabled to pair or take measruements") { (UIAlertAction) in
					self.navigationController?.popViewController(animated: true)
				}
			}
			 */
		}
								
		gblSDK?.battery = { uid, rawData, chargerPlugged, charging, lowBattery, fullBattery in
			log?.v ("battery - '\(uid)': \(rawData), Plugged: \(chargerPlugged), Charging: \(charging), Low: \(lowBattery), Full: \(fullBattery)")
		}
		
		gblSDK?.error = { uid, timeStamp, eventCode in
			log?.v ("Single error - '\(uid)': \(eventCode) @ \(timeStamp)")
		}
		
		gblSDK?.errors = { uid, rawData in
			log?.v ("errors - '\(uid)': \(rawData)")
		}

		gblSDK?.traces = { uid, rawData in
			log?.v ("traces - '\(uid)': \(rawData)")
		}

		gblSDK?.injections = { uid, rawData in
			log?.v ("injections - '\(uid)': \(rawData)")
		}
		
		gblSDK?.time_info = { uid, info in
			log?.v ("time_info - '\(uid)': Info: \(info)")
		}
		
		gblSDK?.disconnected = { uid in
			log?.v ("disconnected - '\(uid)")
		}
		
		gblSDK?.status = { uid, mounted in
			log?.v ("status - '\(uid)': Mounted = \(mounted)")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func clear() {
		prefs.removeDevice(self.id)

		self.id					= ""
		self.attributes			= ""
		self.deviceInfo			= ""
		self.deviceInfo			= ""
		self.indexes			= ""
		
		self.deviceInfoStruct	= nil
		self.attributesStruct	= nil
		self.indexesStruct		= nil
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func update(_ id: String, deviceInfo: String, attributes: String, indexes: String) {
		var properties = [ String : String ]()
		properties["id"]			= id
		properties["deviceInfo"]	= deviceInfo
		properties["attributes"]	= attributes
		properties["indexes"]		= indexes
		
		prefs.setDevice(id, deviceInfo, attributes, indexes)
		
		self.id			= id
		self.deviceInfo	= deviceInfo
		self.attributes	= attributes
		self.indexes	= indexes

		self.mParseDeviceInfo(deviceInfo)
		self.mParseAttributes(attributes)
		self.mParseIndexes(indexes)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func resetDUID() {
		if var indexStruct = self.indexesStruct {
			indexStruct.injection_duid	= 0
			indexStruct.error_duid		= 1
			indexStruct.trace_duid		= 0
			
			do {
				let jsonData = try JSONEncoder().encode(indexStruct)
				if let jsonString = String(data: jsonData, encoding: .utf8) {
					self.indexes		= jsonString
					self.mParseIndexes(jsonString)
					prefs.updateDeviceIndexes(self.id, self.indexes)
				}
				else { log?.e ("Could not encode the indexes structure to reset it") }
			}
			catch { log?.e ("Something went wrong with the indexes structure encoding") }
		}
		else {
			log?.e ("No indexes structure to reset")
		}
	}
}

