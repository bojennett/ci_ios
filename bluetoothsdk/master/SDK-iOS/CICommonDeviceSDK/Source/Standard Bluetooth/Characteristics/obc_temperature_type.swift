//
//  obc_temperature_type.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 7/14/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_temperature_type: ci_obc_template {
	
	class func typeTitle(_ value: UInt8) -> String {
		switch (value) {
		case 0x01: return ("Armpit")
		case 0x02: return ("Body (general)")
		case 0x03: return ("Ear (usually ear lobe)")
		case 0x04: return ("Finger")
		case 0x05: return ("Gastro-intestinal tract")
		case 0x06: return ("Mouth")
		case 0x07: return ("Rectum")
		case 0x08: return ("Toe")
		case 0x09: return ("Ear Drum")
		default: return (String(format: "Unknown 0x%02X", value))
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: didUpdate
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		if let data = data {
			log.v ("\(ciUtilities.hexStringFrom(data))")
			pAttributes["type"] = obc_temperature_type.typeTitle(data[0])

			self.allConfigured?()
		}
	}

}
