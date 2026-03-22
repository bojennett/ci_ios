//
//  obc_weight_scale_feature.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/30/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class obc_weight_scale_feature: ci_obc_template {
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum height_resolution: UInt8 {
		case resolution_unspecified			= 0x00
		case resolution_0p01m				= 0x01
		case resolution_0p005m				= 0x02
		case resolution_0p001m				= 0x03
		case resolution_reserved04			= 0x04
		case resolution_reserved05			= 0x05
		case resolution_reserved06			= 0x06
		case resolution_reserved07			= 0x07
		case resolution_reserved08			= 0x08
		case resolution_reserved09			= 0x09
		case resolution_reserved0a			= 0x0a
		case resolution_reserved0b			= 0x0b
		case resolution_reserved0c			= 0x0c
		case resolution_reserved0d			= 0x0d
		case resolution_reserved0e			= 0x0e
		case resolution_reserved0f			= 0x0f
		
		var name: String {
			switch (self) {
			case .resolution_unspecified	: return ("Unspecified")
			case .resolution_0p01m			: return ("0.01m")
			case .resolution_0p005m			: return ("0.005m")
			case .resolution_0p001m			: return ("0.001m")
			case .resolution_reserved04		: return ("reserved 0x04")
			case .resolution_reserved05		: return ("reserved 0x05")
			case .resolution_reserved06		: return ("reserved 0x06")
			case .resolution_reserved07		: return ("reserved 0x07")
			case .resolution_reserved08		: return ("reserved 0x08")
			case .resolution_reserved09		: return ("reserved 0x09")
			case .resolution_reserved0a		: return ("reserved 0x0a")
			case .resolution_reserved0b		: return ("reserved 0x0b")
			case .resolution_reserved0c		: return ("reserved 0x0c")
			case .resolution_reserved0d		: return ("reserved 0x0d")
			case .resolution_reserved0e		: return ("reserved 0x0e")
			case .resolution_reserved0f		: return ("reserved 0x0f")
			}
		}
	}

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal enum weight_resolution: UInt8 {
		case resolution_unspecified			= 0x00
		case resolution_0p500to1p000		= 0x01
		case resolution_0p200to0p500		= 0x02
		case resolution_0p100to0p200		= 0x03
		case resolution_0p050to0p100		= 0x04
		case resolution_0p020to0p050		= 0x05
		case resolution_0p010to0p020		= 0x06
		case resolution_0p005to0p001		= 0x07
		case resolution_reserved08			= 0x08
		case resolution_reserved09			= 0x09
		case resolution_reserved0a			= 0x0a
		case resolution_reserved0b			= 0x0b
		case resolution_reserved0c			= 0x0c
		case resolution_reserved0d			= 0x0d
		case resolution_reserved0e			= 0x0e
		case resolution_reserved0f			= 0x0f
		
		var name: String {
			switch (self) {
			case .resolution_unspecified	: return ("Unspecified")
			case .resolution_0p500to1p000	: return ("0.5lb to 1.0lb")
			case .resolution_0p200to0p500	: return ("0.2lb to 0.5lb")
			case .resolution_0p100to0p200	: return ("0.1lb to 0.2lb")
			case .resolution_0p050to0p100	: return ("0.05lb to 0.1lb")
			case .resolution_0p020to0p050	: return ("0.02lb to 0.05lb")
			case .resolution_0p010to0p020	: return ("0.01lb to 0.02lb")
			case .resolution_0p005to0p001	: return ("0.005lb to 0.01lb")
			case .resolution_reserved08		: return ("reserved 0x08")
			case .resolution_reserved09		: return ("reserved 0x09")
			case .resolution_reserved0a		: return ("reserved 0x0a")
			case .resolution_reserved0b		: return ("reserved 0x0b")
			case .resolution_reserved0c		: return ("reserved 0x0c")
			case .resolution_reserved0d		: return ("reserved 0x0d")
			case .resolution_reserved0e		: return ("reserved 0x0e")
			case .resolution_reserved0f		: return ("reserved 0x0f")
			}
		}
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override init() {
		super.init()
		
		pAttributes["Time Stamp Supported"]		= "Missing"
		pAttributes["Multiple users Supported"]	= "Missing"
		pAttributes["BMI Suppported"]			= "Missing"
		pAttributes["Weight Resolution"]		= "Missing"
		pAttributes["Height Resolution"]		= "Missing"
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
		read()
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func didUpdateValue(_ data: Data?) {
		super.didUpdateValue(data)
		
		if let data = data {
			if (data.count == 4) {
				log.v ("\(data.hexString)")

				let time_stamp_supported		= ((data[0] & 0x01) != 0)
				let multiple_users_supported	= ((data[0] & 0x02) != 0)
				let bmi_supported				= ((data[0] & 0x04) != 0)
				let weight_resolution_bits		= ((data[0] & 0x78) >> 3)
				
				let height_resolution_bits_lo	= ((data[0] & 0x80) >> 7)
				let height_resolution_bits_hi	= ((data[1] & 0x03) << 1)
				let height_resolution_bits		= height_resolution_bits_hi | height_resolution_bits_lo
							
				var weightResolution			= "Unknown"
				if let test = weight_resolution(rawValue: weight_resolution_bits) {
					weightResolution			= test.name
				}

				var heightResolution			= "Unknown"
				if let test = height_resolution(rawValue: height_resolution_bits) {
					heightResolution			= test.name
				}

				pAttributes["Time Stamp Supported"]		= "\(time_stamp_supported)"
				pAttributes["Multiple users Supported"]	= "\(multiple_users_supported)"
				pAttributes["BMI Suppported"]			= "\(bmi_supported)"
				pAttributes["Weight Resolution"]		= weightResolution
				pAttributes["Height Resolution"]		= heightResolution
				
				self.allConfigured?()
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
