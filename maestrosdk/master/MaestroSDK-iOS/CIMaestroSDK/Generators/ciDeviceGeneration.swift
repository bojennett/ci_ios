//
//  ciDeviceGeneration.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/12/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import UIKit
import CoreTelephony

struct ciDeviceGeneration {
	
	// export type DeviceType = 'Handset' | 'Tablet' | 'Tv' | 'Unknown';
	
	//--------------------------------------------------------------------------------
	// Method Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private static func _getStorageSize() -> [ String : String] {
		var dictionary	= [ String : String ]()

		dictionary["freeStorageBytes"]	= "0"
		dictionary["totalStorageBytes"]	= "0"

		let documentDirectoryPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
		if let last = documentDirectoryPath.last {
			guard
				let systemAttributes = try? FileManager.default.attributesOfFileSystem(forPath: last),
				let freeSize	= systemAttributes[.systemFreeSize] as? NSNumber,
				let totalSize	= systemAttributes[.systemSize] as? NSNumber
			else {
				return (dictionary)
			}

			dictionary["freeStorageBytes"]	= "\(freeSize.int64Value)"
			dictionary["totalStorageBytes"]	= "\(totalSize.int64Value)"

			return (dictionary)
		}

		return (dictionary)
	}
	
	//--------------------------------------------------------------------------------
	// Method Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private static func _getCarrier() -> String {
		let networkInfo	= CTTelephonyNetworkInfo()
		var result		= ""

		if let carriers	= networkInfo.serviceSubscriberCellularProviders {
			for (_, value) in carriers {
				if let carrierName = value.carrierName {
					if (result == "") {
						result = carrierName
					}
					else {
						result = "\(result), \(carrierName)"
					}
				}
			}
		}
		
		if (result == "") { return ("none") }
		return (result)
	}
	
	//--------------------------------------------------------------------------------
	// Method Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private static func _getModelIdentifier() -> String {
		if let simulatorModelIdentifier = ProcessInfo().environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulatorModelIdentifier }
		var sysinfo = utsname()
		uname(&sysinfo) // ignore return value
		return String(bytes: Data(bytes: &sysinfo.machine, count: Int(_SYS_NAMELEN)), encoding: .ascii)!.trimmingCharacters(in: .controlCharacters)
	}

	//--------------------------------------------------------------------------------
	// Method Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func getTelemetry(_ identifier: String) -> [ String : String ] {
		var dictionary	= [ String : String ]()
		
		let storage		= _getStorageSize()
		
		dictionary["appVersion"]		= identifier
		dictionary["systemVersion"]		= UIDevice.current.systemVersion
		dictionary["carrier"]			= _getCarrier()
		dictionary["country"]			= Locale.current.regionCode
		dictionary["locale"]			= Locale.current.languageCode
		dictionary["timezone"]			= TimeZone.current.identifier
		dictionary["deviceType"]		= _getModelIdentifier()
		dictionary["freeStorageBytes"]	= storage["freeStorageBytes"]
		dictionary["totalStorageBytes"]	= storage["totalStorageBytes"]
		dictionary["totalMemoryBytes"]	= "\(ProcessInfo.processInfo.physicalMemory)"
		
		return (dictionary)
	}
	
	//--------------------------------------------------------------------------------
	// Method Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func getDevice() -> [ String : String ] {
		var dictionary	= [ String : String ]()
		dictionary["name"]			= UIDevice.current.name
		dictionary["model"]			= UIDevice.current.model
		dictionary["systemName"]	= "iOS"
		
		if let identifier = UIDevice.current.identifierForVendor {
			dictionary["uniqueId"]	= identifier.uuidString
		}
		else {
			dictionary["uniqueId"]	= "unknown"
		}
		
		return (dictionary)
	}
}
