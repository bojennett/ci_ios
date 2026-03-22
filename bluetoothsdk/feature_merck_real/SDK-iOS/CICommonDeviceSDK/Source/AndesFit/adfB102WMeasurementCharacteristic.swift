//
//  adfB102WMeasurementCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/28/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB102WMeasurementCharacteristic: ci_obc_template {
	var received: (()->())?

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateNotificationState(_ isNotifying: Bool) {
		log.v ("Notifying: \(isNotifying)")
	}

	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		// 20 5B
		// 1E 00 AB 00 61 00 00 00 4A 02 00 00 14 05 0F 0C 14 00
				
		if let data = data {
			let statusByte	= data[0]
			
			let _		= ((statusByte & 0x01) != 0)	// Unit
			let _		= ((statusByte & 0x02) != 0)	// timeStamp
			let _		= ((statusByte & 0x04) != 0)	// heartRate
			let _		= ((statusByte & 0x08) != 0)	// userID
			let _		= ((statusByte & 0x10) != 0)	// status
			let state	= ((statusByte & 0x20) != 0)
			
			// Still measuring... sending current pressure data
			if (state == true) {
				log.v ("Intermediate pressure: \(Int(data[1]))")
				return
			}

			// Measurement finished - high byte is first on all pieces
			if (data.count >= 12) {
				mConfigured = true

				let systolic	= ciUtilities.toBigEndianInt16(data.subdata(in: Range(1...2)))
				let diastolic	= ciUtilities.toBigEndianInt16(data.subdata(in: Range(3...4)))
				let heartRate	= ciUtilities.toBigEndianInt16(data.subdata(in: Range(7...8)))

				var measurement	= [ String : String ]()
				measurement[CIKeys.systolic.rawValue]		= String(format: "%d", systolic)
				measurement[CIKeys.diastolic.rawValue]		= String(format: "%d", diastolic)
				measurement[CIKeys.heart_rate.rawValue]		= String(format: "%d", heartRate)
				measurement[CIKeys.type.rawValue]			= CIMeasurementType.bloodpressure.name
				pMeasurements.append(measurement)
				
				self.received?()
			}
		}
	}

}
