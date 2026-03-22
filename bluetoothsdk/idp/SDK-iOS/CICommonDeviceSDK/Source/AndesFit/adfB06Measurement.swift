//
//  adfB06Measurement.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class adfB06Measurement: ci_obc_template {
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
		log.v ("\(ciUtilities.hexStringFrom(data))")
		mConfigured = true
				
		if let data = data {
			//80 5A 6C 71 68 5F 5C 56 4B 44 42
			if (data[0] == 0x80) { // Plethysmogram
				
			}
			
			//81 45 63 0E
			if (data[0] == 0x81) { // pulse, spo2, perfusion
				if (data.count == 4) {
					let hr				= Int(data[1])
					let spo2			= Int(data[2])
					let perfusion_index	= Int(data[3])
					
					if ((hr != 0xff) && (spo2 != 0x7f) && (perfusion_index != 0)) {	// These values will exist before valid values...
						var measurement	= [ String : String ]()
						measurement[CIKeys.type.rawValue]				= CIMeasurementType.oxygensaturation.name
						measurement[CIKeys.oxygen_saturation.rawValue]	= String(format: "%d", spo2)
						measurement[CIKeys.heart_rate.rawValue]			= String(format: "%d", hr)
						measurement[CIKeys.epoch.rawValue]				= String(format: "%0.0f", Date().timeIntervalSince1970)
						pMeasurements.append(measurement)
						
						self.received?()
					}
				}
			}
		}
	}

}
