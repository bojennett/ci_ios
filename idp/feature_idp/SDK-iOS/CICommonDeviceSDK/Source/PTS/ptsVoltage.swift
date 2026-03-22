//
//  ptsVoltage.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 1/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

struct ptsVoltage {

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func parse(_ response: Data) -> (Bool, Double) {
		let lengthData	= response.subdata(in: Range(NSMakeRange(12, 2))!)
		let length		= Int(ciUtilities.toLittleEndianInt16(lengthData))

		var voltage		= 0.0
		var valid		= false
		
		if ((length + 14) <= response.count) {
			let statusData		= response.subdata(in: Range(NSMakeRange(14, length))!)

			if let voltageString = String(data: statusData, encoding: .utf8) {
				if (voltageString.hasSuffix("V")) {
					let trimmedVoltageString = voltageString.replacingOccurrences(of: "V", with: "")
					if let test = Double(trimmedVoltageString) {
						voltage = test
						valid	= true
					}
				}
			}
		}
		
		return (valid, voltage)
	}

}
