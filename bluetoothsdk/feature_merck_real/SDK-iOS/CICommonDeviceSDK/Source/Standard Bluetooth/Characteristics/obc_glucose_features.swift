//
//  obc_glucose_features.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_glucose_features: ci_obc_template {
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v("Data = \(data.hexString)")

			let supported_features_data		= data.subdata(in: Range(NSMakeRange(0, 2))!)
			let supported_features			= Int(ciUtilities.toLittleEndianUInt16(supported_features_data))
			
			if ((supported_features & 0x0001) != 0) { pAttributes["Low Battery Detection During Measurement Supported"]	= "true" }
			if ((supported_features & 0x0002) != 0) { pAttributes["Sensor Malfunction Detection Supported"]				= "true" }
			if ((supported_features & 0x0004) != 0) { pAttributes["Sensor Sample Size Supported"]						= "true" }
			if ((supported_features & 0x0008) != 0) { pAttributes["Sensor Strip Insertion Error Detection Supported"]	= "true" }
			if ((supported_features & 0x0010) != 0) { pAttributes["Sensor Strip Type Error Detection Supported"]		= "true" }
			if ((supported_features & 0x0020) != 0) { pAttributes["Sensor Result High-Low Detection Supported"]			= "true" }
			if ((supported_features & 0x0040) != 0) { pAttributes["Sensor Temperature High-Low Detection Supported"]	= "true" }
			if ((supported_features & 0x0080) != 0) { pAttributes["Sensor Read Interrupt Detection Supported"]			= "true" }
			if ((supported_features & 0x0100) != 0) { pAttributes["General Device Fault Supported"]						= "true" }
			if ((supported_features & 0x0200) != 0) { pAttributes["Time Fault Supported"]								= "true" }
			if ((supported_features & 0x0400) != 0) { pAttributes["Multiple Bond Supported"]							= "true" }
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
}
