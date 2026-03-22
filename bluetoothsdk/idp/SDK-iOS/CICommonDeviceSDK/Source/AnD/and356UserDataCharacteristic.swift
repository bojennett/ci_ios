//
//  and356UserDataCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/22/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

class and356UserDataCharacteristic: ci_obc_template {
	
	var haveReceivedData: (()->())?

	override class var uuid		: CBUUID {
		return CBUUID(string: "cf1e9812-4fc0-ba70-a9ec-daf768530000")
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
		
		if ((characteristic.properties.contains(.indicate)) ||
			(characteristic.properties.contains(.indicateEncryptionRequired)) ||
			(characteristic.properties.contains(.notify)) ||
			(characteristic.properties.contains(.notifyEncryptionRequired))) {
			enableNotifications()
		}
		else {
			mConfigured	= true
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		if (isNotifying) { mConfigured = true }
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("Do nothing")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.v ("Do nothing")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ value: Data) {
		
		if (value[0] == 0xE3) {
			// E3 00 E6 07 03 16 10 2D 07 C4 03 02
			if (value.count == 12) {
				log.v ("\(ciUtilities.hexStringFrom(value))")
				
				if (value[1] < 0x7f) {
					let epoch	= Int(ob_date_time.getEpoch(value.subdata(in: Range(2...8))))
					let weight	= Int(ciUtilities.toLittleEndianInt16(value.subdata(in: Range(9...10))))
					let floatWeight	= Double(weight) * 0.1
									
					var measurement			= [String : String]()
					measurement[CIKeys.has_bmi_and_height.rawValue]	= "\(false)"
					measurement[CIKeys.has_user_id.rawValue]		= "\(false)"
					measurement[CIKeys.has_timestamp.rawValue]		= "\(true)"
					measurement[CIKeys.user_id.rawValue]			= "\(false)"
					measurement[CIKeys.epoch.rawValue]				= "\(epoch)"
					measurement[CIKeys.weight_units.rawValue]		= (value[11] == 0x02) ? CIWeightUnits.lb.name : CIWeightUnits.kg.name
					measurement[CIKeys.height_units.rawValue]		= (value[11] == 0x02) ? CIHeightUnits.inches.name : CIHeightUnits.meters.name
					measurement[CIKeys.weight_value.rawValue]		= String(format: "%0.2f", floatWeight)
					measurement[CIKeys.bmi_value.rawValue]			= String(format: "%0.2f", 0)
					measurement[CIKeys.height_value.rawValue]		= String(format: "%0.2f", 0)
					measurement[CIKeys.type.rawValue]				= CIMeasurementType.weight.name
					
					pMeasurements.append(measurement)
				}
				else {
					log.e ("Strange index - perhaps no measurements.  Do not add")
				}
				
				haveReceivedData?()
			}
			else {
				log.e ("Incorrect length (\(value.count): \(ciUtilities.hexStringFrom(value))")
			}
		}
		else {
			log.e ("Do not know what to do with data stream: \(ciUtilities.hexStringFrom(value))")
		}
	}

}
