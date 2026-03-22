//
//  waCommonCharacteristic.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 12/1/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class waCommonCharacteristic: ci_obc_template {
	
	enum commandCode: UInt8 {
		case enable				= 0x01
		case accountID			= 0x21
		case ack_disconnect		= 0x22
		case password			= 0xa0
		case randomNumber		= 0xa1
		case timeOffset			= 0x02
		case verificationCode	= 0x20
		case measurement		= 0x19
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pTimeOffset() -> UInt32 {
		let formatter = DateFormatter()
		
		let calendar: Calendar = Calendar.current
		
		formatter.dateFormat = "yyyy/MM/dd hh:mm"
		let date1		= calendar.startOfDay(for: formatter.date(from: "2010/01/01 00:00")!)
		let date2		= Date()
		
		let flags		= NSCalendar.Unit.second
		let components	= (calendar as NSCalendar).components(flags, from: date1, to: date2, options: [])
		
		return UInt32(components.second!).littleEndian
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func pGetEpoch(_ seconds: Int) -> TimeInterval {
		let formatter			= DateFormatter()
		formatter.dateFormat	= "yyyy/MM/dd hh:mm"
		let root_date			= formatter.date(from: "2010/01/01 00:00")!
		let measurement_date	= root_date.addingTimeInterval(TimeInterval(seconds))
		return (measurement_date.timeIntervalSince1970)
	}

}
