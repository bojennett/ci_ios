//
//  Protocol+Network.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/25/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

extension Protocol {
	
	init?(networkResponse response: [String: AnyObject], eTag anETag: String?) {
		
		guard let anIdentifier = response["Id"] as? String else {
			return nil
		}
		
		identifier = anIdentifier
		
		if let nameData = response["Name"] as? [String: AnyObject] {
			name = DisplayBlock(networkResponse: nameData)
		}
		else {
			name = nil
		}

		firstElementIdentifier = response["FirstProtocolElementId"] as? String
		elementsData = response["ProtocolElements"] as? [[String: AnyObject]] ?? []
		isPrivate = response["IsPrivate"] as? Bool
		
		eTag = anETag
	}
}
