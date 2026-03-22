//
//  Preferences.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/27/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import biocorp_btsdk

struct Preferences {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setDevice(_ id: String, data: [ String : String ]) {
		var devices = UserDefaults.standard.value(forKey: "devices") as? [ String : [ String : String ]]

		if (devices == nil) {
			devices = [ String : [ String : String ] ]()
		}

		devices![id] = data
		
		UserDefaults.standard.set(devices!, forKey: "devices")
		UserDefaults.standard.synchronize()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setDevice(_ id: String, _ deviceInfo: String, _ attributes: String, _ indexes: String) {
		var properties	= [ String : String ]()
		properties["id"]			= id
		properties["deviceInfo"]	= deviceInfo
		properties["attributes"]	= attributes
		properties["indexes"]		= indexes
		
		setDevice(id, data: properties)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func updateDeviceIndexes(_ id: String, _ indexes: String) {
		var device = getDevice(id)

		if (device == nil) {
			print ("I cannot find the device of '\(id)' to update.  This is a big problem")
			return
		}
		
		device!["indexes"]	= indexes
		
		setDevice(id, data: device!)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setDeviceInjections(_ id: String, _ injections: String) {
		var device = getDevice(id)

		if (device == nil) {
			print ("I cannot find the device of '\(id)' to update.  This is a big problem")
			return
		}
		
		device!["injections"]	= injections
		
		setDevice(id, data: device!)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setDeviceErrors(_ id: String, _ errors: String) {
		var device = getDevice(id)

		if (device == nil) {
			print ("I cannot find the device of '\(id)' to update.  This is a big problem")
			return
		}
		
		device!["errors"]	= errors
		
		setDevice(id, data: device!)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setDeviceTraces(_ id: String, _ traces: String) {
		var device = getDevice(id)

		if (device == nil) {
			print ("I cannot find the device of '\(id)' to update.  This is a big problem")
			return
		}
		
		device!["traces"]	= traces
		
		setDevice(id, data: device!)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getDevice(_ id: String) -> [ String : String ]? {
		let allDevices = UserDefaults.standard.value(forKey: "devices") as? [ String : [ String : String ]]
		
		if let devices = allDevices {
			if let properties = devices[id] {
				return properties
			}
			
			return nil
		}
		
		return nil
	}
		
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func removeDevice(_ id: String) {
		var allDevices = UserDefaults.standard.value(forKey: "devices") as? [ String : [ String : String ]]
		
		if let devices = allDevices {
			if let _ = devices[id] {
				allDevices!.removeValue(forKey: id)
				
				UserDefaults.standard.set(allDevices!, forKey: "devices")
				UserDefaults.standard.synchronize()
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
	var devices: [ String ] {
		get {
			let allDevices = UserDefaults.standard.value(forKey: "devices") as? [ String : [ String : String ]]
			
			if let devices = allDevices {
				return (Array(devices.keys))
			}
			
			return ([ String ]())
		}
	}
}
