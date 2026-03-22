//
//  obc_glucose_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 10/1/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_glucose_measurement: ci_obc_template {
	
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
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v("Data = \(data.hexString)")
			
			var measurement				= [ String : String ]()
			var timeOffsetPresent		= false
			var concentrationPresent	= false
			var anunciationPresent		= false
			
			var concentrationOffset		= 0
			var anunciationOffset		= 0
			
			let flags	= data[0]
			
			if ((flags & 0x01) != 0) {
				timeOffsetPresent	= true
				measurement["Time Offset Present"] = "true"
			}
			if ((flags & 0x02) != 0) {
				concentrationPresent	= true
				if (timeOffsetPresent  == true) {
					concentrationOffset	= 12
				}
				else {
					concentrationOffset = 10
				}
				measurement["Glucose Concentration, Type and Sample Location Present"] = "true"
			}
			if ((flags & 0x04) != 0) {
				measurement[CIKeys.glucose_units.rawValue] = CIGlucoseUnits.mol_L.name
			}
			else {
				measurement[CIKeys.glucose_units.rawValue] = CIGlucoseUnits.kg_L.name
			}
			if ((flags & 0x08) != 0) {
				anunciationPresent	= true
				if (timeOffsetPresent) {
					if (concentrationPresent) {
						anunciationOffset	= 15
					}
					else {
						anunciationOffset	= 12
					}
				}
				else {
					if (concentrationPresent) {
						anunciationOffset	= 13
					}
					else {
						anunciationOffset	= 10
					}
				}
				measurement["Sensor Status Annunciation Present"] = "true"
			}
			if ((flags & 0x10) != 0) { measurement["Context Information Follows"] = "true" }
			
			let sequenceNumber	= ciUtilities.toLittleEndianInt16(data.subdata(in: Range(NSMakeRange(1, 2))!))
			
			measurement[CIKeys.type.rawValue]	= "bloodglucose"
			measurement["Sequence Number"]		= String(format: "%d", sequenceNumber)
			
			let date_time_data	= data.subdata(in: Range(NSMakeRange(3, 7))!)
			var epoch			= ob_date_time.getEpoch(date_time_data)
			
			if (timeOffsetPresent) {
				let minute_data		= data.subdata(in: Range(NSMakeRange(10, 2))!)
				let offset			= Int(ciUtilities.toLittleEndianInt16(minute_data))
				measurement["Time Offset"]		= String(format: "%d", offset)
				log.v("Had a time offset of '\(offset)' minutes.  Must add to the epoch")
				epoch = epoch + Double(offset * 60)
			}
			
			measurement[CIKeys.epoch.rawValue]	= String(format: "%.0f", epoch)
			measurement[CIKeys.type.rawValue]	= CIMeasurementType.bloodglucose.name
			
			if (concentrationPresent) {
				let concentration_data			= data.subdata(in: Range(NSMakeRange(concentrationOffset, 2))!)
				let concentration				= ciUtilities.toLittleEndianSFloat(concentration_data)
				measurement[CIKeys.glucose_concentration.rawValue]	= String(format: "%0.5f", concentration)
				
				let sample_information			= data[concentrationOffset + 2]
				let sample_location				= sample_information & 0x0f
				let sample_type					= (sample_information & 0xf0) >> 4
				
				if let enumType = CIGlucoseType(rawValue: Int(sample_type)) {
					measurement[CIKeys.glucose_type.rawValue]		= enumType.name
				}
				else {
					measurement[CIKeys.glucose_type.rawValue]		= String(format: "%d", sample_type)
				}
				
				if let enumLocation = CIGlucoseLocation(rawValue: Int(sample_location)) {
					measurement[CIKeys.glucose_location.rawValue]	= enumLocation.name
				}
				else {
					measurement[CIKeys.glucose_location.rawValue]	= String(format: "%d", sample_location)
				}
			}
			
			if (anunciationPresent) {
				let anunciation_data			= data.subdata(in: Range(NSMakeRange(anunciationOffset, 2))!)

				if ((anunciation_data[0] & 0x80) != 0) { measurement["Device battery low at time of measurement"] = "true" }
				if ((anunciation_data[0] & 0x40) != 0) { measurement["Sensor malfunction or faulting at time of measurement"] = "true" }
				if ((anunciation_data[0] & 0x20) != 0) { measurement["Sample size for blood or control solution insufficient at time of measurement"] = "true" }
				if ((anunciation_data[0] & 0x10) != 0) { measurement["Strip insertion error"] = "true" }

				if ((anunciation_data[0] & 0x08) != 0) { measurement["Strip type incorrect for device"] = "true" }
				if ((anunciation_data[0] & 0x04) != 0) { measurement["Sensor result higher than the device can process"] = "true" }
				if ((anunciation_data[0] & 0x02) != 0) { measurement["Sensor result lower than the device can process"] = "true" }
				if ((anunciation_data[0] & 0x01) != 0) { measurement["Sensor temperature too high for valid test/result at time of measurement"] = "true" }

				if ((anunciation_data[1] & 0x80) != 0) { measurement["Sensor temperature too low for valid test/result at time of measurement"] = "true" }
				if ((anunciation_data[1] & 0x40) != 0) { measurement["Sensor read interrupted because strip was pulled too soon at time of measurement"] = "true" }
				if ((anunciation_data[1] & 0x20) != 0) { measurement["General device fault has occurred in the sensor"] = "true" }
				if ((anunciation_data[1] & 0x10) != 0) { measurement["Time fault has occurred in the sensor and time may be inaccurate"] = "true" }
			}
			
			pMeasurements.append(measurement)
			//self.measurementReceived?(measurement)
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
}
