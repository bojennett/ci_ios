//
//  Protocol.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/20/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

struct Protocol {
	
	let identifier: String

	let firstElementIdentifier: String?
	let name: DisplayBlock?
	let elementsData: [[String: AnyObject]]//subject of further improvement
	let isPrivate: Bool?
	let eTag: String?
}
