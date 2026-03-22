//
//  obc_plx_features.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_plx_features: ci_obc_template {
	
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
			
			var hasMeasurementStatusField	= false
			var hasDeviceStatusField		= false
			if ((supported_features & 0x0001) != 0) {
				pAttributes["Measurement Status Support"] = "true"
				hasMeasurementStatusField	= true
			}
			if ((supported_features & 0x0002) != 0) {
				pAttributes["Device and Sensor Status Support"] = "true"
				hasDeviceStatusField		= true
			}
			if ((supported_features & 0x0004) != 0) { pAttributes["Measurement Storage for Spot-Check Measurements"]	= "true" }
			if ((supported_features & 0x0008) != 0) { pAttributes["Timestamp for Spot-check Measurements"]				= "true" }
			if ((supported_features & 0x0010) != 0) { pAttributes["SpO2PR-Fast Metric"]									= "true" }
			if ((supported_features & 0x0020) != 0) { pAttributes["SpO2PR-Slow Metric"]									= "true" }
			if ((supported_features & 0x0040) != 0) { pAttributes["Pulse Amplitude Index field"]						= "true" }
			if ((supported_features & 0x0080) != 0) { pAttributes["Multiple Bonds"]										= "true" }
			
			if (hasMeasurementStatusField) {
				let measurement_status_support_data			= data.subdata(in: Range(NSMakeRange(2, 2))!)
				let measurement_status_support		= Int(ciUtilities.toLittleEndianUInt16(measurement_status_support_data))
				
				if ((measurement_status_support & 0x0020) != 0) { pAttributes["Measurement Ongoing bit"]				= "true" }
				if ((measurement_status_support & 0x0040) != 0) { pAttributes["Early Estimated Data bit"]				= "true" }
				if ((measurement_status_support & 0x0080) != 0) { pAttributes["Validated Data bit"]						= "true" }
				if ((measurement_status_support & 0x0100) != 0) { pAttributes["Fully Qualified Data bit"]				= "true" }
				if ((measurement_status_support & 0x0200) != 0) { pAttributes["Data from Measurement Storage bit"]		= "true" }
				if ((measurement_status_support & 0x0400) != 0) { pAttributes["Data for Demonstration bit"]				= "true" }
				if ((measurement_status_support & 0x0800) != 0) { pAttributes["Data for Testing bit"]					= "true" }
				if ((measurement_status_support & 0x1000) != 0) { pAttributes["Calibration Ongoing bit"]				= "true" }
				if ((measurement_status_support & 0x2000) != 0) { pAttributes["Measurement Unavailable bit"]			= "true" }
				if ((measurement_status_support & 0x4000) != 0) { pAttributes["Questionable Measurement Detected bit"]	= "true" }
				if ((measurement_status_support & 0x8000) != 0) { pAttributes["Invalid Measurement Detected bit"]		= "true" }
			}
			
			if (hasDeviceStatusField) {
				var index	= 2	// Starts after support features
				if (hasMeasurementStatusField) {
					index	= 4	// Nope, starts after measurement status
				}
				
				var device_and_sensor_status_suport_data	= data.subdata(in: Range(NSMakeRange(index, 3))!)
				device_and_sensor_status_suport_data.append(0x00)
				
				let device_and_sensor_status_support	= Int(ciUtilities.toLittleEndianUInt(device_and_sensor_status_suport_data))
				
				if ((device_and_sensor_status_support & 0x00000001) != 0) { pAttributes["Extended Display Update Ongoing bit"]			= "true" }
				if ((device_and_sensor_status_support & 0x00000002) != 0) { pAttributes["Equipment Malfunction Detected bit"]			= "true" }
				if ((device_and_sensor_status_support & 0x00000004) != 0) { pAttributes["Signal Processing Irregularity Detected bit"]	= "true" }
				if ((device_and_sensor_status_support & 0x00000008) != 0) { pAttributes["Inadequite Signal Detected bit"]				= "true" }
				if ((device_and_sensor_status_support & 0x00000010) != 0) { pAttributes["Poor Signal Detected bit"]						= "true" }
				if ((device_and_sensor_status_support & 0x00000020) != 0) { pAttributes["Low Perfusion Detected bit"]					= "true" }
				if ((device_and_sensor_status_support & 0x00000040) != 0) { pAttributes["Erratic Signal Detected bit"]					= "true" }
				if ((device_and_sensor_status_support & 0x00000080) != 0) { pAttributes["Nonpulsatile Signal Detected bit"]				= "true" }
				if ((device_and_sensor_status_support & 0x00000100) != 0) { pAttributes["Questionable Pulse Detected bit"]				= "true" }
				if ((device_and_sensor_status_support & 0x00000200) != 0) { pAttributes["Signal Analysis Ongoing bit"]					= "true" }
				if ((device_and_sensor_status_support & 0x00000400) != 0) { pAttributes["Sensor Interface Detected bit"]				= "true" }
				if ((device_and_sensor_status_support & 0x00000800) != 0) { pAttributes["Sensor Unconnected to User bit"]				= "true" }
				if ((device_and_sensor_status_support & 0x00001000) != 0) { pAttributes["Unknown Sensor Connected bit"]					= "true" }
				if ((device_and_sensor_status_support & 0x00002000) != 0) { pAttributes["Sensor Displaced bit"]							= "true" }
				if ((device_and_sensor_status_support & 0x00004000) != 0) { pAttributes["Sensor Malfunctioning bit"]					= "true" }
				if ((device_and_sensor_status_support & 0x00008000) != 0) { pAttributes["Sensor Disconnected bit"]						= "true" }
			}
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
}
