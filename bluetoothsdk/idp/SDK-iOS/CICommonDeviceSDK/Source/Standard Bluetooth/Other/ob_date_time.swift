//
//  ob_date_time.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 9/30/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

//--------------------------------------------------------------------------------
//
// Bluetooth spec for time format here -
//     https://www.bluetooth.com/specifications/gatt/viewer?attributeXmlFile=org.bluetooth.characteristic.date_time.xml
//
//--------------------------------------------------------------------------------

class ob_date_time {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	class func getBluetoothFormatTime(_ time: TimeInterval) -> Data {
		return getBluetoothFormatTime(Date(timeIntervalSince1970: time))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	class func getBluetoothFormatTime(_ date: Date) -> Data {
		let calendar	= Calendar(identifier: .gregorian)
		
		// extract date components from object
		var year				= calendar.component(.year, from: date)
		var month				= calendar.component(.month, from: date)
		var day					= calendar.component(.day, from: date)
		var hour				= calendar.component(.hour, from: date)
		var minutes				= calendar.component(.minute, from: date)
		var seconds				= calendar.component(.second, from: date)
		var day_of_week			= calendar.component(.weekday, from: date) // Unused
		var fractions_of_second	= 0	// Unused
		var adjust_reason		= 0	// Unused

		// add components into buffer in the right format
		if let data = NSMutableData(capacity: 10 * MemoryLayout<UInt8>.size) {
			data.append(&year, length: MemoryLayout<UInt16>.size)
			data.append(&month, length: MemoryLayout<UInt8>.size)
			data.append(&day, length: MemoryLayout<UInt8>.size)
			data.append(&hour, length: MemoryLayout<UInt8>.size)
			data.append(&minutes, length: MemoryLayout<UInt8>.size)
			data.append(&seconds, length: MemoryLayout<UInt8>.size)
			data.append(&day_of_week, length: MemoryLayout<UInt8>.size)
			data.append(&fractions_of_second, length: MemoryLayout<UInt8>.size)
			data.append(&adjust_reason, length: MemoryLayout<UInt8>.size)
			return data as Data
		}

		return (Data())
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	class func getEpoch(_ rawTime: Data) -> TimeInterval {
		if (rawTime.count >= 7) {	// Properly formatted data...
			let years_data	= (rawTime as Data).subdata(in: Range(NSMakeRange(0, 2))!)
			let years		= Int(ciUtilities.toLittleEndianUInt16(years_data))
			let months		= Int((rawTime as Data)[2])
			let days		= Int((rawTime as Data)[3])
			let hours		= Int((rawTime as Data)[4])
			let minutes		= Int((rawTime as Data)[5])
			let seconds		= Int((rawTime as Data)[6])

			let calendar	= Calendar(identifier: .gregorian)
			let components	= DateComponents(year: years, month: months, day: days, hour: hours, minute: minutes, second: seconds)
			
			let date		= calendar.date(from: components)!
			return (date.timeIntervalSince1970)
		}
		else {
			return (TimeInterval(0))
		}
	}
}
