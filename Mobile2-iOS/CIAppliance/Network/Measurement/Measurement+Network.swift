//
//  Measurement+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension Measurement.ProcessingType {
	
	func toNetworkParameter() -> String? {
		
		var parameter: String?
		
		switch(self) {
		case .Testing:
			parameter = "Testing"
		case .Production:
			parameter = "Production"
		default:
			break
		}
		
		return parameter
	}
}
