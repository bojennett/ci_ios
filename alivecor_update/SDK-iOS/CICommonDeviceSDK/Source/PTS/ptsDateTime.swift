//
//  ptsDateTime.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 1/29/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

struct ptsDateTime {

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func parse(_ response: Data) -> (Bool, Date) {
		var dateTime	= Date()
		var valid		= false
		
		let lengthData	= response.subdata(in: Range(NSMakeRange(12, 2))!)
		let length		= Int(ciUtilities.toLittleEndianInt16(lengthData))

		if (length == 7) {
			let yearBytes	= response.subdata(in: Range(NSMakeRange(14, 2))!)
			let year		= Int(ciUtilities.toLittleEndianInt16(yearBytes))
			let month		= Int(response[16])
			let day			= Int(response[17])
			let hour		= Int(response[18])
			let minute		= Int(response[19])
			let second		= Int(response[20])

			let calendar	= Calendar(identifier: .gregorian)
			let components	= DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second)

			dateTime		= calendar.date(from: components)!
			//return (date.timeIntervalSince1970)
			valid			= true
		}
		
		return (valid, dateTime)
	}

}
