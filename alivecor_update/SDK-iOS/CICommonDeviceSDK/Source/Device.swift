//
//  Device.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/13/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class Device {
	var peripheral		: CBPeripheral?
	var object			: ci_device_template?
	var type			: CIDeviceType
	var ts28b			: iHealthTS28B?
	var spirobank		: mirSpirobank?
	var isPairing		: Bool
	var isEmulated		: Bool
	var compareUUID		: String

	init() {
		type			= .none
		isEmulated		= false
		isPairing		= false
		compareUUID		= ""
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setAttributes(_ attributes: String) {
		var attributeStruct: [ String : [ String : String ]]
		
		do {
			if let jsonData = attributes.data(using: .utf8) {
				attributeStruct	= try JSONDecoder().decode([ String : [ String : String ]].self, from: jsonData)
			}
			else {
				attributeStruct = [ String : [ String : String]]()
			}
		}
		catch {
			log.e ("\(error.localizedDescription)")
			attributeStruct = [ String : [ String : String]]()
		}
		
		if let custom = attributeStruct[CIAttributeKeys.custom.rawValue] {
			if let dis = attributeStruct[CIAttributeKeys.device_information_service.rawValue] {
				if let name = dis["Manufacturer Name String"] {
					if name.lowercased().contains("emulated") {
						log.i ("This is an emulated device")
						isEmulated = true
					}
				}
			}
			
			if let identifier = custom["identifier"] {
				compareUUID = identifier
			}
		}
		
		log.w ("CompareUUID: \(compareUUID)")
	}

}
