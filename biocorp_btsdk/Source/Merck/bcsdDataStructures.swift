//
//  bcsdMeasurementResult.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/25/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

public struct bcsdIndexes: Codable {
	public var error_duid		: Int	= 1	// First error is irrelevant so we're told
	public var trace_duid		: Int	= 0
	public var injection_duid	: Int	= 0
	public var rtc_id			: Int	= 0
	public var offset			: Int	= 0
}

public struct bcsdRawTimeDatum: Codable {
	public var timestamp_GL		: Int
	public var rid				: Int
	public var rtc_id			: Int
	public var offset			: Int
	
	init() {
		timestamp_GL			= 0
		rid						= 0
		rtc_id					= 0
		offset					= 0
	}
}

public struct bcsdRawDatum: Codable {
	public var timestamp_GL		: Int
	public var raw_data			: String
	
	init() {
		timestamp_GL			= 0
		raw_data				= ""
	}
}

public struct bcsdDeviceInformation: Codable {
	public var timestamp_GL			: Int		= 0
	public var manufacturerName		: String	= ""
	public var modelNumber			: String	= ""
	public var serialNumber			: String	= ""
	public var hardwareRevision		: String	= ""
	public var firmwareRevision		: String	= ""
	public var softwareRevision		: String	= ""
	public var hardwareSerialNumber	: String	= ""
}

public struct bcsdAttributes: Codable {
	public var key			: String	= ""
	public var rID			: Int		= 0
}
