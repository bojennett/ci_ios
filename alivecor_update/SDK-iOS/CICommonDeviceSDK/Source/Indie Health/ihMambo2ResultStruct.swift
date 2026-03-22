//
//  ihMambo2ResultStruct.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 4/2/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

internal class ihMambo2ResultStruct: measurementStruct {
	var statistics	: [ String : String ]
	var finished	: Bool
	
	override init() {
		finished	= false
		statistics	= [ String : String ]()
		
		super.init()
	}
	
	init(statistics: [ String : String ], finished: Bool) {
		self.statistics = statistics
		self.finished	= finished
		
		super.init()
	}
	
	required init(from decoder: Decoder) throws {
		fatalError("init(from:) has not been implemented")
	}

	//--------------------------------------------------------------------------------
	//
	// JSON encoder - there are never 'measurements' for this, just the statistics
	// package.  So make sure it always returns something if it can encode
	//
	//--------------------------------------------------------------------------------
	override var json: String? {
		do {
			let jsonData = try JSONEncoder().encode(self)
			if let jsonString = String(data: jsonData, encoding: .utf8) { return jsonString }
			return nil
		}
		catch { return nil }
	}

}
