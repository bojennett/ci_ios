//
//  obc_weight_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/30/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_weight_measurement: ci_obc_template {
	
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
			if (data.count >= 3) {
				log.v ("\(data.hexString)")
				let flags 				= data[0]
				let is_imperial			= ((flags & 0x01) != 0)
				let has_timestamp		= ((flags & 0x02) != 0)
				let has_user_id			= ((flags & 0x04) != 0)
				let has_bmi_and_height	= ((flags & 0x08) != 0)
				
				var weight				= Double(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range(1...2))))
				if (is_imperial == true) {
					weight			= weight * 0.01		// Resolution is 0.01 lb
				}
				else {
					weight			= weight * 0.005	// Resolution is 0.005 kg
				}

				var timestamp		= 0
				var index			= 3
				if (has_timestamp == true) {
					if (data.count >= (index + 7)) {
						timestamp	= Int(ob_date_time.getEpoch(data.subdata(in: Range((index + 0)...(index + 6)))))
						index		= index + 7
					}
				}
				
				var user_id			= 0
				if (has_user_id == true) {
					if (data.count >= (index + 1)) {
						user_id		= Int(data[index])
						index		= index + 1
					}
				}
				
				var bmi		= Double(0.0)
				var height	= Double(0.0)
				if (has_bmi_and_height == true) {
					bmi		= Double(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range((index + 0)...(index + 1))))) * 0.1
					height	= Double(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range((index + 2)...(index + 3)))))
					
					if (is_imperial == true) {
						height			= height * 0.1		// Resolution is 0.1 in
					}
					else {
						height			= height * 0.001	// Resolution is 0.001 m
					}

				}
				
				var measurement			= [String : String]()
				measurement[CIKeys.has_bmi_and_height.rawValue]	= "\(has_bmi_and_height)"
				measurement[CIKeys.has_user_id.rawValue]		= "\(has_user_id)"
				measurement[CIKeys.has_timestamp.rawValue]		= "\(has_timestamp)"
				measurement[CIKeys.user_id.rawValue]			= "\(user_id)"
				measurement[CIKeys.epoch.rawValue]				= "\(timestamp)"
				measurement[CIKeys.weight_units.rawValue]		= (is_imperial == true) ? CIWeightUnits.lb.name : CIWeightUnits.kg.name
				measurement[CIKeys.height_units.rawValue]		= (is_imperial == true) ? CIHeightUnits.inches.name : CIHeightUnits.meters.name
				measurement[CIKeys.weight_value.rawValue]		= String(format: "%0.2f", weight)
				measurement[CIKeys.bmi_value.rawValue]			= String(format: "%0.2f", bmi)
				measurement[CIKeys.height_value.rawValue]		= String(format: "%0.2f", height)
				measurement[CIKeys.type.rawValue]				= CIMeasurementType.weight.name
				
				pMeasurements.append(measurement)
			}
			else {
				log.e ("Not the right number of bytes: \(data.count)")
			}
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}

}
