//
//  waBloodPressureMeasurementCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class waBloodPressureMeasurementCharacteristic: waCommonCharacteristic {
	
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
		log.e("Don't know what to do")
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
			//let units			= Int(value[0])
			let systolicBytes	= data.subdata(in: 1..<3)
			let diastolicBytes	= data.subdata(in: 3..<5)
			//let mapBytes		= value.subdata(in: 5..<7)
			let timeStampBytes	= data.subdata(in: 7..<11)
			let hrBytes			= data.subdata(in: 11..<13)
			//let statusBytes	= value.subdata(in: 14..<16)
			//let battery		= Int(value[16])
			
			let systolic		= Int(ciUtilities.toLittleEndianUInt16(systolicBytes))
			let diastolic		= Int(ciUtilities.toLittleEndianUInt16(diastolicBytes))
			//let map			= Int(Utilities.toLittleEndianUInt16(mapBytes))
			let timeStamp		= Int(ciUtilities.toLittleEndianInt(timeStampBytes))
			let hr				= Int(ciUtilities.toLittleEndianUInt16(hrBytes))
			//let status		= Int(Utilities.toLittleEndianUInt16(statusBytes))
			
			//let patientMeasurement	= PatientMeasurement(systolic: systolic, diastolic: diastolic, heartRate: hr, timeStamp: waCommon.getDate(timeStamp))
			
			let formatter			= DateFormatter()
			formatter.dateFormat	= "yyyy-MM-dd'T'hh:mm:ssZZZZ"
			let epoch				= pGetEpoch(timeStamp)

			var measurement			= [ String : String ]()
			measurement[CIKeys.systolic.rawValue]	= String(format: "%d", systolic)
			measurement[CIKeys.diastolic.rawValue]	= String(format: "%d", diastolic)
			measurement[CIKeys.heart_rate.rawValue]	= String(format: "%d", hr)
			measurement[CIKeys.epoch.rawValue]		= String(format: "%0.0f", epoch)
			measurement[CIKeys.type.rawValue]		= CIMeasurementType.bloodpressure.name

			pMeasurements.append(measurement)

			measurementReceived?()
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
		
	}
}
