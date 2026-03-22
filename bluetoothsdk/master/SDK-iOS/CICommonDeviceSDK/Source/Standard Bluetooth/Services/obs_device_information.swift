//
//  obs_device_information.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/19/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obs_device_information: ci_obs_template {
	internal var mDiscoveredCount		= 0
	internal var mReadCount				= 0
			
	//--------------------------------------------------------------------------------
	//
	// Return the service UUID string -> This is a class var, so you do not
	// need to create an instance of the object to use it
	//
	//--------------------------------------------------------------------------------
	override class var scan_service		: CBUUID { return org_bluetooth_service.device_information.UUID }
	
	override class func discover_characteristics() -> [ CBUUID ] {
		var uuids			= [ CBUUID ]()
		
		uuids.append (org_bluetooth_characteristic.system_id.UUID)
		uuids.append (org_bluetooth_characteristic.model_number_string.UUID)
		uuids.append (org_bluetooth_characteristic.serial_number_string.UUID)
		uuids.append (org_bluetooth_characteristic.firmware_revision_string.UUID)
		uuids.append (org_bluetooth_characteristic.hardware_revision_string.UUID)
		uuids.append (org_bluetooth_characteristic.software_revision_string.UUID)
		uuids.append (org_bluetooth_characteristic.manufacturer_name_string.UUID)
		uuids.append (org_bluetooth_characteristic.ieee_11073_20601_regulatory_certification_data_list.UUID)
		uuids.append (org_bluetooth_characteristic.pnp_id.UUID)
		
		return (uuids)
	}
	
	override class func hit(_ characteristic: CBCharacteristic) -> Bool {
		if let enumUUID = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			switch (enumUUID) {
			case .system_id						: return true
			case .model_number_string			: return true
			case .serial_number_string			: return true
			case .firmware_revision_string		: return true
			case .hardware_revision_string		: return true
			case .software_revision_string		: return true
			case .manufacturer_name_string		: return true
			case .ieee_11073_20601_regulatory_certification_data_list	: return true
			case .pnp_id						: return true
			default								: return false
			}
		}

		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func isConfigured() -> Bool {
		return (mReadCount == mDiscoveredCount)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscoverCharacteristic(_ characteristic: CBCharacteristic) {
		if let uuid = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			log.v ("\(uuid)")
			if (pPairing == true) {
				var found = true
				
				switch (uuid) {
				case .system_id						: pPeripheral?.readValue(for: characteristic)
				case .model_number_string			: pPeripheral?.readValue(for: characteristic)
				case .serial_number_string			: pPeripheral?.readValue(for: characteristic)
				case .firmware_revision_string		: pPeripheral?.readValue(for: characteristic)
				case .hardware_revision_string		: pPeripheral?.readValue(for: characteristic)
				case .software_revision_string		: pPeripheral?.readValue(for: characteristic)
				case .manufacturer_name_string		: pPeripheral?.readValue(for: characteristic)
				case .ieee_11073_20601_regulatory_certification_data_list	: pPeripheral?.readValue(for: characteristic)
				case .pnp_id						: pPeripheral?.readValue(for: characteristic)
				default:
					found = false
					log.e ("Unknown: \(uuid)")
				}
				
				if (found == true) { mDiscoveredCount = mDiscoveredCount + 1 }
			}
			else {
				self.allConfigured?()
			}
		}
		else {
			log.e ("Unknown: \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue(_ characteristic: CBCharacteristic) {
		if let value = characteristic.value {
			log.v("\(characteristic.prettyID()): Data = \(ciUtilities.hexStringFrom(value))")
		}
		else {
			log.v("Unknown \(characteristic.prettyID())")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ characteristic: CBCharacteristic) {
		mReadCount = mReadCount + 1
		
		if let uuid = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
			log.v ("\(uuid)")
		}
		else {
			log.e ("UNKNOWN \(characteristic.prettyID())")
		}
		
		if let value = characteristic.value {
			
			var stringValue		: String = ""
			
			if let test = String(data: value, encoding: .utf8) {
				stringValue	= test
			}
			else {
				stringValue	= "\(ciUtilities.hexStringFrom(value))".uppercased()
			}
			
			if let uuid = org_bluetooth_characteristic(rawValue: characteristic.prettyID()) {
				pAttributes[uuid.title] = stringValue
			}
			else {
				log.e ("Cannot make string for UNKNOWN \(characteristic.prettyID()): \(ciUtilities.hexStringFrom(value))")
			}
		}
		else {
			log.v ("\(characteristic.prettyID()): No data")
		}
		
		if (mReadCount == mDiscoveredCount) { self.allConfigured?() }
	}
}
