//
//  ptsTestResult.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A Bennett on 2/11/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class ptsTestResult {
	var deviceID			: String = ""
	var testID				: String = ""
	var testType			: String = ""
	var testResultValue		: String = ""
	var testResultUnits		: String = ""
	var qcCodeResult		: String = ""
	var remainingTests		: String = ""
	var lotCode				: String = ""
	var epoch				: Double
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mGetEpoch(_ rawTime: Data) -> Double {
		let years_data	= rawTime.subdata(in: Range(NSMakeRange(0, 2))!)
		let years		= Int(ciUtilities.toLittleEndianUInt16(years_data))
		let months		= Int((rawTime as Data)[2])
		let days		= Int((rawTime as Data)[3])
		let hours		= Int((rawTime as Data)[4])
		let minutes		= Int((rawTime as Data)[5])
		let seconds		= Int((rawTime as Data)[6])

		let calendar	= Calendar(identifier: .gregorian)
		let components	= DateComponents(year: years, month: months, day: days, hour: hours, minute: minutes, second: seconds)
		
		let date		= calendar.date(from: components)!
		return (Double(date.timeIntervalSince1970))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mBuildStringBytes(_ data: Data, start: Int, length: Int) -> Data {
		var result		= Data()
		var termination			= false
		for i in start..<(start + length) {
			if (termination == false) {
				if (data[i] == 0x00) {	// Termination character
					termination = true
				}
				else {
					result.append(data[i])
				}
			}
		}
		
		return (result)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		deviceID			= ""
		testID				= ""
		testType			= ""
		testResultValue		= ""
		testResultUnits		= ""
		qcCodeResult		= ""
		remainingTests		= ""
		lotCode				= ""
		epoch				= Double(0)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func parse(_ response: Data) -> (Bool) {
		if (response.count < 100) { return (false) }
		
		var valid				= true
		let deviceIDData		= mBuildStringBytes(response, start:  4, length: 16)
		let testIDData			= mBuildStringBytes(response, start: 20, length:  6)
		let testTypeData		= mBuildStringBytes(response, start: 26, length: 12)
		let testResultValueData	= mBuildStringBytes(response, start: 38, length:  8)
		let testResultUnitsData	= mBuildStringBytes(response, start: 46, length: 15)
		let qcCodeResultData	= mBuildStringBytes(response, start: 61, length: 10)
		let remainingTestsData	= mBuildStringBytes(response, start: 71, length:  6)
		let lotCodeData			= mBuildStringBytes(response, start: 77, length: 16)

		if let test = String(data: deviceIDData, encoding: .utf8) { deviceID = test }
		else {
			log.e ("Device ID bytes didn't result in a string: \(ciUtilities.hexStringFrom(deviceIDData))")
			valid	= false
		}
		
		if let test = String(data: testIDData, encoding: .utf8) { testID = test }
		else {
			log.e ("Test ID bytes didn't result in a string: \(ciUtilities.hexStringFrom(testIDData))")
			valid	= false
		}

		if let test = String(data: testTypeData, encoding: .utf8) { testType = test }
		else {
			log.e ("Test Type bytes didn't result in a string: \(ciUtilities.hexStringFrom(testTypeData))")
			valid	= false
		}

		if let test = String(data: testResultValueData, encoding: .utf8) { testResultValue = test }
		else {
			log.e ("Test result value bytes didn't result in a string: \(ciUtilities.hexStringFrom(testResultValueData))")
			valid	= false
		}

		if let test = String(data: testResultUnitsData, encoding: .utf8) { testResultUnits = test }
		else {
			log.e ("Test result units bytes didn't result in a string: \(ciUtilities.hexStringFrom(testResultUnitsData))")
			valid	= false
		}

		if let test = String(data: qcCodeResultData, encoding: .utf8) { qcCodeResult = test }
		else {
			log.e ("QC Code Result bytes didn't result in a string: \(ciUtilities.hexStringFrom(qcCodeResultData))")
			valid	= false
		}

		if let test = String(data: remainingTestsData, encoding: .utf8) { remainingTests = test }
		else {
			log.e ("Rermaining tests bytes didn't result in a string: \(ciUtilities.hexStringFrom(remainingTestsData))")
			valid	= false
		}

		if let test = String(data: lotCodeData, encoding: .utf8) { lotCode = test }
		else {
			log.e ("Lot code bytes didn't result in a string: \(ciUtilities.hexStringFrom(lotCodeData))")
			valid	= false
		}
		
		epoch = mGetEpoch(response.subdata(in: Range(NSMakeRange(93, 7))!))

		return (valid)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func dump() {
		log.v ("Device ID:         \(deviceID)")
		log.v ("Test ID:           \(testID)")
		log.v ("Test Type:         \(testType)")
		log.v ("Test Result Value: \(testResultValue)")
		log.v ("Test Result Units: \(testResultUnits)")
		log.v ("QC Code Result:    \(qcCodeResult)")
		log.v ("Remaining Tests:   \(remainingTests)")
		log.v ("Lot Code:          \(lotCode)")
		log.v ("Epoch:             \(epoch)")
	}
}
