//
//  waWeightMeasurementCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class waWeightMeasurementCharacteristic: waCommonCharacteristic {
	
	var measurementReceived			: (()->())?
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDiscover(_ peripheral: CBPeripheral, characteristic: CBCharacteristic) {
		super.didDiscover(peripheral, characteristic: characteristic)
		self.enableNotifications()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didDisconnect() {
		log.v ("")
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didWriteValue() {
		log.e ("Don't know what to do")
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
			if let command = commandCode(rawValue: data[0]) {
				switch (command) {
				case .measurement:
					var weightBytes		= data.subdata(in: 1..<4)
					weightBytes.append(0x00)
						
					let exp					= ~data[4] + 1
					let base				= pow(10.0, (-1.0 * Double(exp)))
					
					let timeStampBytes		= data.subdata(in: 5..<9)
					//let status			= value[10]
					
					let rawWeight			= ciUtilities.toLittleEndianUInt32(weightBytes)
					let weight				= base * Double(rawWeight)
					let timeStamp			= ciUtilities.toLittleEndianInt(timeStampBytes)

					let epoch				= pGetEpoch(timeStamp)
					
					var measurement			= [ String : String ]()
					measurement[CIKeys.type.rawValue]			= CIMeasurementType.weight.name
					measurement[CIKeys.epoch.rawValue]			= String(format: "%0.0f", epoch)
					measurement[CIKeys.weight_value.rawValue]	= String(format: "%0.2f", weight)
					measurement[CIKeys.weight_units.rawValue]	= CIWeightUnits.kg.name
					
					pMeasurements.append(measurement)

					measurementReceived?()
					
				default:
					log.e ("\(command): \(data.hexString) - should not get")
				}
			}
			else {
				log.e ("NON-DECODABLE COMMAND: \(String(format: "0x%02x", data[0]))")
			}
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
		
	}
}
