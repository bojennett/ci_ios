//
//  HealthSession.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 4/15/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

struct HealthSession {

	let identifier: String
	
	let startDate: NSDate
	let startTimeZone: String
	let completionDate: NSDate?
	let completionTimeZone: String?
	let submissionDate: NSDate?

	let order: Int
	let isPrivate: Bool?
}
