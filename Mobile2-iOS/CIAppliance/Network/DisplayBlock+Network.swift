//
//  DisplayBlock+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/25/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension DisplayBlock {

	init?(networkResponse response: [String: AnyObject]) {
		
		guard let aText = response["Value"] as? String else {
			return nil
		}
		
		text = aText
		
		details = response["Description"] as? String
		language = response["Language"] as? String
		pronounciation = response["Pronounciation"] as? String
	}
}
