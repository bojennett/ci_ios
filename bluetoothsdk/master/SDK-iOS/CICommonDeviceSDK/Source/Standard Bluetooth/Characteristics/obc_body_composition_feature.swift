//
//  obc_body_composition_feature.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/11/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class obc_body_composition_feature: ci_obc_template {

	override class var uuid		: CBUUID { return org_bluetooth_characteristic.body_composition_feature.UUID }

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		super.init()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		read()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ value: Data) {
		log.e ("\(value)")
		mConfigured = true
		/*
		if (value.count == 4) {
			log.v ("\(ciUtilities.hexStringFrom(value))")

			let time_stamp_supported		= ((value[0] & 0x01) != 0)
			let multiple_users_supported	= ((value[0] & 0x02) != 0)
			let bmi_supported				= ((value[0] & 0x04) != 0)
			let weight_resolution_bits		= ((value[0] & 0x78) >> 3)
			
			let height_resolution_bits_lo	= ((value[0] & 0x80) >> 7)
			let height_resolution_bits_hi	= ((value[1] & 0x03) << 1)
			let height_resolution_bits		= height_resolution_bits_hi | height_resolution_bits_lo
						
			var weightResolution			= "Unknown"
			if let test = weight_resolution(rawValue: weight_resolution_bits) {
				weightResolution			= test.name
			}

			var heightResolution			= "Unknown"
			if let test = height_resolution(rawValue: height_resolution_bits) {
				heightResolution			= test.name
			}

			pAttributes["Time Stamp Supported"]		= "\(time_stamp_supported)"
			pAttributes["Multiple users Supported"]	= "\(multiple_users_supported)"
			pAttributes["BMI Suppported"]			= "\(bmi_supported)"
			pAttributes["Weight Resolution"]		= weightResolution
			pAttributes["Height Resolution"]		= heightResolution
			
			mConfigured = true
			self.allConfigured?()
		}
		else {
			log.e ("Not the right number of bytes: \(value.count)")
		}
		*/
	}

}
