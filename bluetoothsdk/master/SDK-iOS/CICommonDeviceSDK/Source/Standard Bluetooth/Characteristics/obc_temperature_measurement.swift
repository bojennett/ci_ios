//
//  obc_temperature_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_temperature_measurement: ci_obc_template {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("(\(isNotifying)) - do nothing")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		//04 62 0E 00 FE 02
		if let data = data {
			log.v ("\(ciUtilities.hexStringFrom(data))")
			let flags				= data[0]
			let temperature_bytes	= data.subdata(in: Range(1...4))
			
			let isFarenheit			= ((flags & 0x01) != 0)
			let has_ts				= ((flags & 0x02) != 0)
			let has_location		= ((flags & 0x04) != 0)
			
			let temperature			= ciUtilities.toLittleEndianFLOAT(temperature_bytes)
			var timestamp			= 0
			var location			= "Not Specified"
			
			if (has_ts == true) {
				let ts_bytes	= data.subdata(in: Range(5...8))
				timestamp		= Int(ciUtilities.toLittleEndianUInt32(ts_bytes))

				if (has_location) {
					location	= obc_temperature_type.typeTitle(data[9])
				}
			}
			else {
				timestamp		= Int(Date().timeIntervalSince1970)

				if (has_location) {
					location	= obc_temperature_type.typeTitle(data[5])
				}
			}
			
			var thisMeasurement = [ String : String ]()
			thisMeasurement[CIKeys.type.rawValue]			= CIMeasurementType.thermometer.name
			thisMeasurement[CIKeys.temperature.rawValue]	= String(format: "%0.1f", temperature)
			thisMeasurement[CIKeys.location.rawValue]		= location
			thisMeasurement[CIKeys.epoch.rawValue]			= String(format: "%d", timestamp)			
			if (isFarenheit == true) {
				thisMeasurement[CIKeys.temp_units.rawValue]	= CITemperatureUnits.farenheit.name
			}
			else {
				thisMeasurement[CIKeys.temp_units.rawValue]	= CITemperatureUnits.celsius.name
			}

			
			self.pMeasurements.append(thisMeasurement)
		}
	}

}
