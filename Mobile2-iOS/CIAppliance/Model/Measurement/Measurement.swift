//
//  Measurement.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class Measurement: NSObject {

	init(UID UIDValue: String, date dateValue: NSDate, timeZone timeZoneValue: NSTimeZone, manual manualValue: NSNumber, processingType processingTypeValue: ProcessingType, deviceInfo deviceInfoValue: NSData?, deviceRawData deviceRawDataValue: NSData?) {
		
		UID = UIDValue
		date = dateValue
		timeZone = timeZoneValue
		manual = manualValue
		processingType = processingTypeValue
		deviceInfo = deviceInfoValue
		deviceRawData = deviceRawDataValue
		
		super.init()
	}
	
	let UID: String
	let date: NSDate
	let timeZone: NSTimeZone
	let manual: NSNumber
	let processingType: ProcessingType
	let deviceInfo: NSData?
	let deviceRawData: NSData?
	
	@objc enum ProcessingType: UInt16 {
		
		case None
		case Testing
		case Production
	}
}
