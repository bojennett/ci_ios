//
//  measurementStruct.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/29/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

internal class measurementStruct: Codable {
	var battery			: Int
	var measurements	: [[ String : String ]]
	
	init() {
		battery			= -1
		measurements	= [[ String : String ]]()
	}
	
	init(measurements: [[ String : String ]]) {
		self.battery		= -1
		self.measurements	= measurements
	}

	init(battery: Int, measurements: [[ String : String ]]) {
		self.battery		= battery
		self.measurements	= measurements
	}

	//--------------------------------------------------------------------------------
	//
	// JSON encoder
	//
	//--------------------------------------------------------------------------------
	var json: String? {
		if (measurements.count > 0) {
			do {
				let jsonData = try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
				return nil
			}
			catch { return nil }
		}
		
		return nil
	}

}
