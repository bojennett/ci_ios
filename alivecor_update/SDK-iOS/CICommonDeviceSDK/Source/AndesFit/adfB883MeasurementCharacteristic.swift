//
//  adfB883MeasurementCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB883MeasurementCharacteristic: ci_obc_template {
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
		// CA 00 02 69 - intermediate
		// CB 00 02 65 - final (kg)    -> 61.3
		// CB 01 05 48 - final (lbs)   -> 135.2
				
		if let data = data {
			if (data.count == 4) {
				
				let unit	= data[1]
				let value	= Double(ciUtilities.toBigEndianInt16(data.subdata(in: Range(2...3)))) / 10	// high byte is first
				
				// Still measuring... sending current pressure data
				if (data[0] == 0xCA) {
					log.v ("Intermediate result: \(value) \(unit)")
					return
				}

				// Measurement finished - wait for kg result
				if ((data[1] & 0x01) == 0) {
					log.i ("Finished: \(ciUtilities.hexStringFrom(data))")

					mConfigured = true

					var measurement	= [ String : String ]()
					measurement[CIKeys.weight_units.rawValue]	= CIWeightUnits.kg.name
					measurement[CIKeys.weight_value.rawValue]	= String(format: "%0.1f", value)
					measurement[CIKeys.type.rawValue]			= CIMeasurementType.weight.name
					pMeasurements.append(measurement)
					
					self.received?()
				}
			}
		}
	}

}
