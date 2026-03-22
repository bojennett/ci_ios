//
//  omronCustomChar8ff.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 11/10/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation

class omronCustomChar8ff: ci_obc_template {
	
	internal var mFirstPacket	: Bool = true
	
	override class var uuid		: CBUUID {
		return CBUUID(string: "8FF2DDFB-4A52-4CE5-85A4-D2F97917792A")
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		
		if (!(mConfigured)) {
			enableNotifications()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		log.v ("\(ciUtilities.hexStringFrom(data))")
		
		if let data = data {
			if (mFirstPacket) {
				mFirstPacket = false
				
				if (data.count == 19) {
					let flags_0		= data[0]
					let is_imperial	= ((flags_0 & 0x01) != 0)
					//let flags_1 = data[1] // always fixed and we don't care
					//let flags_2 = data[2] // always fixed and we don't care
					
					//let sequence	= Int(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range(3...4))))
					let weight_raw	= Int(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range(5...6))))
					let weight		= Double(Double(weight_raw) / 100)
					
					let epoch		= ob_date_time.getEpoch(data.subdata(in: Range(7...13)))
					
					let user_id		= Int(data[14])
					//let bmi_raw		= Int(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range(15...16))))
					//let bmi			= Double(Double(bmi_raw) / 10)
					//let height		= Int(ciUtilities.toLittleEndianUInt16(data.subdata(in: Range(17...18))))
					
					var measurement			= [String : String]()
					measurement[CIKeys.has_bmi_and_height.rawValue]	= "false"
					measurement[CIKeys.has_user_id.rawValue]		= "true"
					measurement[CIKeys.has_timestamp.rawValue]		= "true"
					measurement[CIKeys.user_id.rawValue]			= "\(user_id)"
					measurement[CIKeys.epoch.rawValue]				= String(format: "%0.0f", epoch)
					measurement[CIKeys.weight_units.rawValue]		= (is_imperial == true) ? CIWeightUnits.lb.name : CIWeightUnits.kg.name
					//measurement[CIKeys.height_units.rawValue]		= (is_imperial == true) ? CIHeightUnits.inches.name : CIHeightUnits.meters.name
					measurement[CIKeys.weight_value.rawValue]		= String(format: "%0.2f", weight)
					//measurement[CIKeys.bmi_value.rawValue]			= String(format: "%0.2f", bmi)
					//measurement[CIKeys.height_value.rawValue]		= String(format: "%0.2f", height)
					measurement[CIKeys.type.rawValue]				= CIMeasurementType.weight.name
					
					//log.v ("\(measurement)")
					
					pMeasurements.append(measurement)
				}
				else {
					log.e ("Data size is wrong for packet 1 of 2.  Recieved size = \(data.count)")
				}
				
			}
			else {
				mFirstPacket = true
				if (data.count == 16) {
					// We do not care about this packet for weight
				}
				else {
					log.e ("Data size is wrong for packet 2 of 2.  Recieved size = \(data.count)")
				}
			}
		}
		else {
			log.e ("No data received")
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		// do nothing...
	}
	
	//--------------------------------------------------------------------------------
	// Function Name
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		if (isNotifying) {
			mConfigured = true
		}
	}
}
