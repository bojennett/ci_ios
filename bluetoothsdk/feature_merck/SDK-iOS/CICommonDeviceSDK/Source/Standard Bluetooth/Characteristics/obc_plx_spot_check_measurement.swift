//
//  obc_plx_spot_check_measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation
import CoreBluetooth

class obc_plx_spot_check_measurement: ci_obc_template {
	var measurementReceived: (()->())?
		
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

			let flags		= data[0]
			let status_data	= data.subdata(in: Range(NSMakeRange(12, 2))!)
			
			let status		= ciUtilities.toLittleEndianInt16(status_data)
			
			if (status & 0x100 == 0x100) && // ensure measurement is good, as indicated by "fully qualified" bit
				(flags & 0xf == 0xf) { // and the expected fields present in the data
				let spo2_data	= data.subdata(in: Range(NSMakeRange( 1, 2))!)
				let hr_data		= data.subdata(in: Range(NSMakeRange( 3, 2))!)
				let time_data	= data.subdata(in: Range(NSMakeRange( 5, 7))!)

				let spo2		= ciUtilities.toLittleEndianSFloat(spo2_data)
				let hr			= ciUtilities.toLittleEndianSFloat(hr_data)
				let epoch		= ob_date_time.getEpoch(time_data)// _getEpochFromBluetoothTime(time_data)
				
				var measurement	= [ String : String ]()
				measurement[CIKeys.type.rawValue]				= CIMeasurementType.oxygensaturation.name
				measurement[CIKeys.oxygen_saturation.rawValue]	= String(format: "%0.0f", spo2)
				measurement[CIKeys.heart_rate.rawValue]			= String(format: "%0.0f", hr)
				measurement[CIKeys.epoch.rawValue]				= String(format: "%0.0f", epoch)
				pMeasurements.append(measurement)

				measurementReceived?()
			}
		}
		else {
			log.e ("No data provided.  Cannot continue")
		}
	}
}
