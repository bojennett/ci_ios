//
//  bcsdMeasurementResult.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 3/25/22.
//  Copyright © 2022 Care Innovations. All rights reserved.
//

import Foundation

public struct bcsdIndexes: Codable {
	public var error_duid			: Int
	public var trace_duid			: Int
	public var injection_duid		: Int
	public var rtc_id				: Int
	public var peripheral_offset	: Int

	init() {
		error_duid					= 0
		trace_duid					= 0
		injection_duid				= 0
		rtc_id						= 0
		peripheral_offset			= 0
	}
}

public struct bcsdRawDeviceInfo: Codable {
	public var timestamp_GL				: Int
	public var manufacturer_name		: String
	public var model_number				: String
	public var serial_number			: String
	public var hardware_revision		: String
	public var firmware_revision		: String
	public var software_revision		: String
	public var hardware_serial_number	: String
	
	init() {
		timestamp_GL			= 0
		manufacturer_name		= ""
		model_number			= ""
		serial_number			= ""
		hardware_revision		= ""
		firmware_revision		= ""
		software_revision		= ""
		hardware_serial_number	= ""
	}
}

public struct bcsdRawTimeDatum: Codable {
	public var timestamp_GL			: Int
	public var rid						: Int
	public var rtc_id					: Int
	public var offset					: Int
	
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

public struct bcsdRawData: Codable {
	public var trace_history			: [ bcsdRawDatum ]
	public var power_management			: [ bcsdRawDatum ]
	public var device_easylog_status	: [ bcsdRawDatum ]
	public var injection_history		: [ bcsdRawDatum ]
	public var error_history			: [ bcsdRawDatum ]
	public var device_connection_status	: [ bcsdRawDatum ]
	public var time_info				: [ bcsdRawTimeDatum ]
	public var device_info				: bcsdRawDeviceInfo
	
	init() {
		trace_history				= [ bcsdRawDatum ]()
		power_management			= [ bcsdRawDatum ]()
		device_easylog_status		= [ bcsdRawDatum ]()
		injection_history			= [ bcsdRawDatum ]()
		error_history				= [ bcsdRawDatum ]()
		device_connection_status	= [ bcsdRawDatum ]()
		time_info					= [ bcsdRawTimeDatum ]()
		device_info					= bcsdRawDeviceInfo()
	}
}

public struct bcsdMeasurementResult: Codable {
	public var next_indexes		: bcsdIndexes
	public var data				: bcsdRawData
	
	init() {
		next_indexes			= bcsdIndexes()
		data					= bcsdRawData()
	}
}

