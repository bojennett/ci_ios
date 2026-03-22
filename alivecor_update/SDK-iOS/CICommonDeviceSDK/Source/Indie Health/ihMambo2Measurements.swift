//
//  ihMambo2Measurements.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/22/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

class ihMambo2Measurements {

	//--------------------------------------------------------------------------------
	//
	// Sleep (movement?) information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSleep: Encodable {
		var epoch		: Int
		var status		: Int
		
		init() {
			epoch		= 0
			status		= 0
		}
		
		init(_ epoch: Int, status: UInt8) {
			self.epoch		= epoch
			self.status		= Int(status)
		}
		
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// HR Intervals
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboHRIntervals: Encodable {
		var epoch		: Int
		var interval	: [Int]

		init() {
			epoch		= 0
			interval	= [Int]()
		}

		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}
	
	//--------------------------------------------------------------------------------
	//
	// Heart rate information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboHR: Encodable {
		var epoch		: Int
		var heartRate	: Int
		
		init() {
			epoch		= 0
			heartRate	= 0
		}
		
		init(_ epoch: Int, heartRate: UInt8) {
			self.epoch		= epoch
			self.heartRate	= Int(heartRate)
		}
		
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Calorie information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboCalories: Encodable {
		var epoch		: Int
		var calories	: Int
		
		init() {
			epoch		= 0
			calories	= 0
		}
		
		init(_ epoch: Int, calories: Int) {
			self.epoch		= epoch
			self.calories	= calories
		}
		
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode "Pace" information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSportModePace: Encodable {
		var epoch		: Int
		var pace		: Int
		
		init() {
			epoch		= 0
			pace		= 0
		}
		
		init(_ epoch: Int, pace: Int) {
			self.epoch	= epoch
			self.pace	= pace
		}
		
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Daytime data (daily or hourly) information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboDaytime:  Encodable {
		var epoch			: Int
		var steps			: Int
		
		var exercise_amt	: Double
		var calories		: Double
		
		var exercise_time	: Int
		var distance		: Int
		
		var battery_level	: Int
		var battery_voltage	: Double
			
		init() {
			epoch			= 0
			steps			= 0
			exercise_amt	= 0.0
			calories		= 0.0
			exercise_time	= 0
			distance		= 0
			battery_level	= 0
			battery_voltage	= 0.0
		}
		
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode pause and resume times
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboPause: Encodable {
		var pause_epoch		: Int
		var resume_epoch	: Int
		
		init() {
			pause_epoch		= 0
			resume_epoch	= 0
		}

		init(pause: Int, resume: Int) {
			self.pause_epoch		= pause
			self.resume_epoch		= resume
		}

		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode pause and resume times
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboStats: Encodable {
		var max		: Int
		var average	: Int
		
		init() {
			max		= 0
			average	= 0
		}

		init(max: Int, average: Int) {
			self.max		= max
			self.average	= average
		}

		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode Running (old) information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSportModeDataRunning: Encodable {
		var start_epoch			: Int
		var end_epoch			: Int
		var length				: Int
		var steps				: Int
		var distance			: Int
		var calories			: Int
		var heart_rate			: ihMamboStats
		var stride_frequency	: ihMamboStats
		var pauses				: [ihMamboPause]
		
		init() {
			start_epoch			= 0
			end_epoch			= 0
			length				= 0
			steps				= 0
			distance			= 0
			calories			= 0
			heart_rate			= ihMamboStats()
			stride_frequency	= ihMamboStats()
			pauses				= [ihMamboPause]()
		}
			
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode Swimming information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSportModeDataSwimming: Encodable {
		var start_epoch			: Int
		var end_epoch			: Int
		var length				: Int
		var laps				: Int
		var distance			: Int
		var calories			: Int
		
		init() {
			start_epoch			= 0
			end_epoch			= 0
			length				= 0
			laps				= 0
			distance			= 0
			calories			= 0
		}
			
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}

	//--------------------------------------------------------------------------------
	//
	// Sports Mode (other) information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSportModeDataCycling: Encodable {
		var start_epoch			: Int
		var end_epoch			: Int
		var length				: Int
		var calories			: Int
		var distance			: Int
		var heart_rate			: ihMamboStats
		var speed				: ihMamboStats
		var pauses				: [ihMamboPause]
		
		init() {
			start_epoch			= 0
			end_epoch			= 0
			length				= 0
			calories			= 0
			distance			= 0
			heart_rate			= ihMamboStats()
			speed				= ihMamboStats()
			pauses				= [ihMamboPause]()
		}
			
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}


	//--------------------------------------------------------------------------------
	//
	// Sports Mode (other) information
	//
	//--------------------------------------------------------------------------------
	internal class ihMamboSportModeDataOther: Encodable {
		var start_epoch			: Int
		var end_epoch			: Int
		var length				: Int
		var steps				: Int
		var calories			: Int
		var distance			: Int
		var heart_rate			: ihMamboStats
		var speed				: ihMamboStats
		var cadence_exists		: Bool
		var cadence				: ihMamboStats
		var pauses				: [ihMamboPause]
		
		init() {
			start_epoch			= 0
			end_epoch			= 0
			length				= 0
			steps				= 0
			calories			= 0
			distance			= 0
			heart_rate			= ihMamboStats()
			speed				= ihMamboStats()
			cadence_exists		= false
			cadence				= ihMamboStats()
			pauses				= [ihMamboPause]()
		}
			
		func jsonRepresentation() -> String {
			do {
				let jsonMeasurement	= try JSONEncoder().encode(self)
				if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
					return(jsonString)
				}
				return ("Cannot JSON-ize object")
			}
			catch { return("Cannot encode object") }
		}
	}


	//--------------------------------------------------------------------------------
	//
	// Measurement objects
	//
	//--------------------------------------------------------------------------------
	internal var mDaily					: [ihMamboDaytime]?
	internal var mHourly				: [ihMamboDaytime]?
	internal var mHR					: [ihMamboHR]?
	internal var mRunHR					: [ihMamboHR]?
	internal var mNightTime				: [ihMamboSleep]?
	internal var mCalories				: [ihMamboCalories]?
	internal var mHRIntervals			: [ihMamboHRIntervals]?
	internal var mRunningState			: [ihMamboSportModeDataRunning]?
	internal var mSportsModePace		: [ String : [ihMamboSportModePace]]?
	internal var mSportsModeCalorie		: [ String : [ihMamboCalories]]?
	internal var mSportsModeHR			: [ String : [ihMamboHR]]?
	internal var mSportsModeRunningOld	: [ihMamboSportModeDataRunning]?
	internal var mSportsModeSwimming	: [ihMamboSportModeDataSwimming]?
	internal var mSportsModeCycling		: [ihMamboSportModeDataCycling]?
	internal var mSportsModeOther		: [ String : [ihMamboSportModeDataOther]]?

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseNighttimeData(_ data: Data?) -> [ihMamboSleep] {
		var samples			= [ihMamboSleep]()

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x52

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(3...6))))
			let resolution		= Int(data[7])
			
			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(8...9)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			
			let sleep_status	= data.subdata(in: Range(12...(data.count - 5)))	// Remove CRC32 at end
			
			var index	= 0
			while (index < sleep_status.count) {
				let sample	= sleep_status[index]
				if ((sample & 0x80) != 0) {
					let actual_sample = sample & 0x7f
					let count = sleep_status[index + 1]
					
					for _ in 0..<count {
						samples.append(ihMamboSleep(timestamp, status: actual_sample))
						timestamp	= timestamp + (resolution * 5)	// Resolution is in 5 second units
					}
					
					index 			= index + 2	// Took two bytes to figure out the sleep value
				}
				else {
					samples.append(ihMamboSleep(timestamp, status: sample))
					timestamp		= timestamp + (resolution * 5)	// Resolution is in 5 second units
					index			= index + 1	// Took one byte to figure out the sleep value
				}
			}
			
			log.v ("NightTime (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("Nighttime      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("               : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("               : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("               : Sleep Status: \(ciUtilities.hexStringFrom(sleep_status)) => \(sleep_status.count)")
		}
		else {
			log.e ("No data in the night time data packet")
		}
		
		return (samples)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseHRIntervalsData(_ data: Data?) -> ihMamboHRIntervals {
		let sample			= ihMamboHRIntervals()

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x75

			sample.epoch		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(3...6))))

			sample.interval.append(Int(ciUtilities.toBigEndianUInt16(data.subdata(in: Range( 7...8 )))))
			sample.interval.append(Int(ciUtilities.toBigEndianUInt16(data.subdata(in: Range( 9...10)))))
			sample.interval.append(Int(ciUtilities.toBigEndianUInt16(data.subdata(in: Range(11...12)))))
						
			log.v ("Calories  (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("Calories       : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("               : Timestamp: \(sample.epoch)")
			log.v ("               : Intervals: \(sample.jsonRepresentation())")
		}
		else {
			log.e ("No data in the calories data packet")
		}
		
		return (sample)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseHeartRateData(_ data: Data?) -> [ihMamboHR] {
		var samples			= [ihMamboHR]()

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x52 or 0x73

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(3...6))))
			let resolution		= Int(data[7])

			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(8...9)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			
			let raw_samples		= data.subdata(in: Range(12...(data.count - 5)))	// Remove CRC32 at end
			
			for thisSample in raw_samples {
				samples.append(ihMamboHR(timestamp, heartRate: thisSample))
				timestamp		= timestamp + (resolution * 5)	// Resolution is in 5 second units
			}
			
			log.v ("HeartRate (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("HeartRate      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("               : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("               : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("               : Heart Rate: \(ciUtilities.hexStringFrom(raw_samples)) => \(raw_samples.count)")
		}
		else {
			log.e ("No data in the heart rate data packet")
		}
		
		return (samples)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseCalorieData(_ data: Data?) -> [ihMamboCalories] {
		var samples			= [ihMamboCalories]()

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x7F

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(3...6))))
			let resolution		= Int(data[7])

			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(8...9)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			
			let raw_samples		= data.subdata(in: Range(12...(data.count - 5)))	// Remove CRC32 at end
			
			var first			= true
			var sample			= 0
			for thisSample in raw_samples {	// Samples are UInt16, not UInt8
				if (first) {
					sample		= Int(thisSample) << 8
					first		= false
				}
				else {
					sample		= sample + Int(thisSample)
					first		= true
					samples.append(ihMamboCalories(timestamp, calories: sample))
					timestamp	= timestamp + (resolution * 5)	// Resolution is in 5 second units
				}
			}
			
			log.v ("Calories  (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("Calories       : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("               : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("               : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("               : Calories: \(samples) => \(samples.count)")
		}
		else {
			log.e ("No data in the calories data packet")
		}
		
		return (samples)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseSportsModeHeartRateData(_ data: Data?) -> (String, [ihMamboHR]) {
		var samples				= [ihMamboHR]()
		var type				= "UNKNOWN (UNKNOWN)"

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x52 or 0x73
			if let mode = ihMamboUtilities.sport_modes(rawValue: data[3]) {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "\(mode.title) \(sub_mode.title)"
				}
				else {
					type		= "\(mode.title) (UNKNOWN)"
				}
			}
			else {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "UNKNOWN \(sub_mode.title)"
				}
				else {
					type		= "UNKNOWN (UNKNOWN)"
				}
			}

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(5...8))))
			let resolution		= Int(data[9])

			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(12...13)))
			
			let raw_samples		= data.subdata(in: Range(14...(data.count - 5)))	// Remove CRC32 at end
			
			for thisSample in raw_samples {
				samples.append(ihMamboHR(timestamp, heartRate: thisSample))
				timestamp		= timestamp + (resolution * 5)	// Resolution is in 5 second units
			}
			
			log.v ("SM HR (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("SM HR      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("           : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("           : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("           : SM HR Type: \(type)")
			log.v ("           : SM HR: \(ciUtilities.hexStringFrom(raw_samples)) => \(raw_samples.count)")
		}
		else {
			log.e ("No data in the heart rate data packet")
		}
		
		return (type, samples)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseSportsModeCalorieData(_ data: Data?) -> (String, [ihMamboCalories]) {
		var samples				= [ihMamboCalories]()
		var type				= "UNKNOWN (UNKNOWN)"

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x7F
			if let mode = ihMamboUtilities.sport_modes(rawValue: data[3]) {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "\(mode.title) \(sub_mode.title)"
				}
				else {
					type		= "\(mode.title) (UNKNOWN)"
				}
			}
			else {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "UNKNOWN \(sub_mode.title)"
				}
				else {
					type		= "UNKNOWN (UNKNOWN)"
				}
			}

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(5...8))))
			let resolution		= Int(data[9])

			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(12...13)))
			
			let raw_samples		= data.subdata(in: Range(14...(data.count - 5)))	// Remove CRC32 at end
			
			var first			= true
			var sample			= 0
			for thisSample in raw_samples {	// Samples are UInt16, not UInt8
				if (first) {
					sample		= Int(thisSample) << 8
					first		= false
				}
				else {
					sample		= sample + Int(thisSample)
					first		= true
					samples.append(ihMamboCalories(timestamp, calories: sample))
					timestamp	= timestamp + (resolution * 5)	// Resolution is in 5 second units
				}
			}
			
			log.v ("SM Calories (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("SM Calories      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("                 : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("                 : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("                 : SM Calorie Type: \(type)")
			log.v ("                 : SM Calories: \(samples) => \(samples.count)")
		}
		else {
			log.e ("No data in the sports mode HR data packet")
		}
		
		return (type, samples)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseSportsModePaceData(_ data: Data?) -> (String, [ihMamboSportModePace]) {
		var samples				= [ihMamboSportModePace]()
		var type				= "UNKNOWN (UNKNOWN)"

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0xE4
			if let mode = ihMamboUtilities.sport_modes(rawValue: data[3]) {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "\(mode.title) \(sub_mode.title)"
				}
				else {
					type		= "\(mode.title) (UNKNOWN)"
				}
			}
			else {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "UNKNOWN \(sub_mode.title)"
				}
				else {
					type		= "UNKNOWN (UNKNOWN)"
				}
			}

			var timestamp		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(5...8))))
			let resolution		= Int(data[9])

			let unsent_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(10...11)))
			let current_count	= ciUtilities.toBigEndianUInt16(data.subdata(in: Range(12...13)))
			
			let raw_samples		= data.subdata(in: Range(14...(data.count - 5)))	// Remove CRC32 at end
			
			var first			= true
			var sample			= 0
			for thisSample in raw_samples {	// Samples are UInt16, not UInt8
				if (first) {
					sample		= Int(thisSample) << 8
					first		= false
				}
				else {
					sample		= sample + Int(thisSample)
					first		= true
					samples.append(ihMamboSportModePace(timestamp, pace: sample))
					timestamp	= timestamp + (resolution * 5)	// Resolution is in 5 second units
				}
			}
			
			log.v ("PACE      (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("PACE           : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("               : Timestamp: \(timestamp) - resolution: \(resolution)")
			log.v ("               : unsent_count: \(unsent_count), current_count: \(current_count)")
			log.v ("               : Pace Type: \(type)")
			log.v ("               : Pace: \(samples) => \(samples.count)")
		}
		else {
			log.e ("No data in the sports mode pace data packet")
		}
		
		return (type, samples)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseDaytimeData(_ data: Data?) -> [ihMamboDaytime] {
		var samples			= [ihMamboDaytime]()

		if let data = data {
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x51 or 0x53

			log.v ("Daytime Data (len): \(data.count)")
			log.v ("Daytime Data (raw): \(ciUtilities.hexStringFrom(data))")

			var index			= 3
			while (index < (data.count - 5)) {
				let end_index			= index + 19
				log.v ("Get data from \(index) to \(end_index).  Total length is \(data.count)")
				let sample_raw			= data.subdata(in: Range((index)...(end_index)))
				let sample				= ihMamboDaytime()
				var steps_data			= Data()
				steps_data.append(0x00)	// Make a 32-bit value
				steps_data.append(contentsOf: sample_raw.subdata(in: Range(0...2)))

				sample.steps			= Int(ciUtilities.toBigEndianUInt32(steps_data))
				sample.epoch			= Int(ciUtilities.toBigEndianUInt32(sample_raw.subdata(in: Range(3...6))))
				
				sample.exercise_amt		= ciUtilities.toBigEndianSFloat(sample_raw.subdata(in: Range(7...8)))
				sample.calories			= Double(ciUtilities.toBigEndianFLOAT(sample_raw.subdata(in: Range(9...12))))

				sample.exercise_time	= Int(ciUtilities.toBigEndianUInt16(sample_raw.subdata(in: Range(13...14))))
				sample.distance			= Int(ciUtilities.toBigEndianUInt16(sample_raw.subdata(in: Range(15...16))))
				sample.battery_level	= Int(sample_raw[17] & 0x07)
				sample.battery_voltage	= 1.6 + (Double(Int(sample_raw[18])) * 0.01)

				samples.append(sample)

				index = index + 19
			}
			
			log.v ("Daytime Data     : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			for sample in samples {
				log.v ("                 : \(sample.epoch) -> \(sample.jsonRepresentation())")
			}
		}
		else {
			log.e ("No data in the daytime/hourly data packet")
		}
		
		return (samples)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseRunningState(_ data: Data?) -> ihMamboSportModeDataRunning {
		log.v ("")
		
		let sample = ihMamboSportModeDataRunning()
		
		if let data = data {
			log.v ("\(data.count) -> \(ciUtilities.hexStringFrom(data))")
			
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x72

			let pauses			= Int(data[3])
			sample.start_epoch	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(4...7))))
			
			var index		= 8
			var pause_count	= 0
			while (pause_count < pauses) {
				let pause	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 0)...(index + 3)))))
				let resume	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 4)...(index + 7)))))
				sample.pauses.append(ihMamboPause(pause: pause, resume: resume))
				
				pause_count	= pause_count + 1
				index		= index + 8
			}
			
			let remaining	= data.subdata(in: Range((index + 0)...(data.count - 5)))
			sample.end_epoch				= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(0...3))))
			sample.length					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(4...5))))
			var steps_data	= Data()
			steps_data.append(0x00)	// Make a 32-bit value
			steps_data.append(contentsOf: remaining.subdata(in: Range(6...8)))
			sample.steps					= Int(ciUtilities.toBigEndianUInt32(steps_data))
			sample.distance					= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(9...10))))
			sample.calories					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(11...14)))) / 10
			sample.heart_rate.max			= Int(remaining[15])
			sample.heart_rate.average		= Int(remaining[16])
			sample.stride_frequency.max		= Int(remaining[17])
			sample.stride_frequency.average	= Int(remaining[18])

			log.v ("Running State (raw): \(ciUtilities.hexStringFrom(data))")
			log.v ("Running State      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
			log.v ("                   : Data: \(sample.start_epoch) => \(sample.jsonRepresentation())")
						
		}
		else {
			log.e ("No data in the sports mode pace data packet")
		}
		
		return (sample)
	}


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func parseSportsModeData(_ data: Data?) -> (Bool, String, ihMamboSportModeDataRunning?, ihMamboSportModeDataCycling?, ihMamboSportModeDataSwimming?, ihMamboSportModeDataOther?) {
		
		log.v ("")
		
		let sample_running_old	= ihMamboSportModeDataRunning()
		let sample_cycling		= ihMamboSportModeDataCycling()
		let sample_swimming		= ihMamboSportModeDataSwimming()
		let sample_other		= ihMamboSportModeDataOther()
		var type				= "UNKNOWN (UNKNOWN)"
		var object_type			= ihMamboUtilities.sport_type.none

		if let data = data {
			log.v ("\(data.count) -> \(ciUtilities.hexStringFrom(data))")
			
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0xE4
			if let mode = ihMamboUtilities.sport_modes(rawValue: data[3]) {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "\(mode.title) \(sub_mode.title)"
					switch (mode) {
					case .running_old	: object_type = .running_old
					case .cycling		: object_type = .cycling
					case .swimming		: object_type = .swimming
					default				: object_type = .other
					}
				}
				else {
					type		= "\(mode.title) (UNKNOWN)"
				}
			}
			else {
				if let sub_mode = ihMamboUtilities.sub_sport_modes(rawValue: data[4]) {
					type		= "UNKNOWN \(sub_mode.title)"
				}
				else {
					type		= "UNKNOWN (UNKNOWN)"
				}
			}

			switch (object_type) {
			case .none:	return (false, type, nil, nil, nil, nil)
			case .running_old:
				let pauses			= Int(data[9]) - 1
				sample_running_old.start_epoch	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(10...13))))
				
				var index		= 14
				var pause_count	= 0
				while (pause_count < pauses) {
					let pause	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 0)...(index + 3)))))
					let resume	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 4)...(index + 7)))))
					sample_running_old.pauses.append(ihMamboPause(pause: pause, resume: resume))
					
					pause_count	= pause_count + 1
					index		= index + 8
				}
				
				let remaining	= data.subdata(in: Range((index + 0)...(data.count - 5)))
				sample_running_old.end_epoch				= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(0...3))))
				sample_running_old.length					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(4...5))))
				var steps_data	= Data()
				steps_data.append(0x00)	// Make a 32-bit value
				steps_data.append(contentsOf: remaining.subdata(in: Range(6...8)))
				sample_running_old.steps					= Int(ciUtilities.toBigEndianUInt32(steps_data))
				sample_running_old.distance					= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(9...10))))
				sample_running_old.calories					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(11...14)))) / 10
				sample_running_old.heart_rate.max			= Int(remaining[15])
				sample_running_old.heart_rate.average		= Int(remaining[16])
				sample_running_old.stride_frequency.max		= Int(remaining[17])
				sample_running_old.stride_frequency.average	= Int(remaining[18])

				log.v ("Sport Run Old (raw): \(ciUtilities.hexStringFrom(data))")
				log.v ("Sport Run Old      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
				log.v ("                   : Data Type: \(type)")
				log.v ("                   : Data: \(sample_running_old.start_epoch) => \(sample_running_old.jsonRepresentation())")
				
				return (true, type, sample_running_old, nil, nil, nil)

			case .cycling:
				// No flags (bytes 5 and 6) for cycling
				let pauses			= Int(data[7]) - 1
				sample_cycling.start_epoch	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(8...11))))
				
				log.e ("Holy moly: pauses is \(pauses)")
				
				var index		= 12
				var pause_count	= 0
				while (pause_count < pauses) {
					let pause	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 0)...(index + 3)))))
					let resume	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 4)...(index + 7)))))
					log.e ("Pause #\(pause_count) - start: \(pause), pause stop: \(resume)")
					sample_cycling.pauses.append(ihMamboPause(pause: pause, resume: resume))
					
					pause_count	= pause_count + 1
					index		= index + 8
				}
				
				let remaining	= data.subdata(in: Range((index + 0)...(data.count - 5)))
				
				log.e ("Holy moly: remaining data to parse is: \(remaining.count) bytes -> \(ciUtilities.hexStringFrom(remaining))")
				sample_cycling.end_epoch				= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(0...3))))
				sample_cycling.length					= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(4...5))))
				sample_cycling.calories					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(6...9)))) / 10
				sample_cycling.heart_rate.max			= Int(remaining[10])
				sample_cycling.heart_rate.average		= Int(remaining[11])
				sample_cycling.speed.max				= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(12...13))))
				sample_cycling.speed.average			= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(14...15))))
				sample_cycling.distance					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(16...19))))
				
				log.v ("Sport Cycling (raw): \(ciUtilities.hexStringFrom(data))")
				log.v ("Sport Cycling      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
				log.v ("                  : Data Type: \(type)")
				log.v ("                  : Data: \(sample_cycling.start_epoch) => \(sample_cycling.jsonRepresentation())")
				return (true, type, nil, sample_cycling, nil, nil)

			case .swimming:
				sample_swimming.start_epoch	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range( 9...12))))
				sample_swimming.end_epoch		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(13...16))))
				sample_swimming.laps			= Int(ciUtilities.toBigEndianUInt16(data.subdata(in: Range(17...18))))
				sample_swimming.calories		= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(19...22)))) / 10

				log.v ("Sport Swimming (raw): \(ciUtilities.hexStringFrom(data))")
				log.v ("Sport Swimming      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
				log.v ("                    : Data Type: \(type)")
				log.v ("                    : Data: \(sample_swimming.start_epoch) => \(sample_swimming.jsonRepresentation())")
				
				return (true, type, nil, nil, sample_swimming, nil)

			case .other:
				let flags			= Int(ciUtilities.toBigEndianUInt16(data.subdata(in: Range(5...6))))
				let pauses			= Int(data[7]) - 1
				sample_other.start_epoch	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range(8...11))))
				
				log.e ("Holy moly: pauses is \(pauses)")
				
				var index		= 12
				var pause_count	= 0
				while (pause_count < pauses) {
					let pause	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 0)...(index + 3)))))
					let resume	= Int(ciUtilities.toBigEndianUInt32(data.subdata(in: Range((index + 4)...(index + 7)))))
					log.e ("Pause #\(pause_count) - start: \(pause), pause stop: \(resume)")
					sample_other.pauses.append(ihMamboPause(pause: pause, resume: resume))
					
					pause_count	= pause_count + 1
					index		= index + 8
				}
				
				let remaining	= data.subdata(in: Range((index + 0)...(data.count - 5)))
				
				log.e ("Holy moly: remaining data to parse is: \(remaining.count) bytes -> \(ciUtilities.hexStringFrom(remaining))")
				sample_other.end_epoch					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(0...3))))
				sample_other.length						= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(4...5))))
				var steps_data	= Data()
				steps_data.append(0x00)	// Make a 32-bit value
				steps_data.append(contentsOf: remaining.subdata(in: Range(6...8)))
				sample_other.steps						= Int(ciUtilities.toBigEndianUInt32(steps_data))
				sample_other.calories					= Int(ciUtilities.toBigEndianUInt32(remaining.subdata(in: Range(9...12)))) / 10
				sample_other.heart_rate.max				= Int(remaining[13])
				sample_other.heart_rate.average			= Int(remaining[14])
				sample_other.speed.max					= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(15...16))))
				sample_other.speed.average				= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(17...18))))
				sample_other.distance					= Int(ciUtilities.toBigEndianUInt16(remaining.subdata(in: Range(19...22))))

				if (flags != 0) {
					sample_other.cadence_exists			= true
					sample_other.cadence.max			= Int(remaining[23])
					sample_other.cadence.average		= Int(remaining[24])
				}
				else {
					sample_other.cadence_exists			= false
				}

				log.v ("Sport Other (raw): \(ciUtilities.hexStringFrom(data))")
				log.v ("Sport Other      : Version \(String(format: "0x%04x", version)), Command: \(String(format: "0x%02x", command))")
				log.v ("                 : Data Type: \(type)")
				log.v ("                 : Data: \(sample_other.start_epoch) => \(sample_other.jsonRepresentation())")
				
				return (true, type, nil, nil, nil, sample_other)
			}
			
		}
		else {
			log.e ("No data in the sports mode pace data packet")
		}
		
		return (false, "No Data", nil, nil, nil, nil)
	}

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		mDaily					= [ihMamboDaytime]()
		mHourly					= [ihMamboDaytime]()
		mHR						= [ihMamboHR]()
		mRunHR					= [ihMamboHR]()
		mNightTime				= [ihMamboSleep]()
		mCalories				= [ihMamboCalories]()
		mHRIntervals			= [ihMamboHRIntervals]()
		mRunningState			= [ihMamboSportModeDataRunning]()
		mSportsModePace			= [ String : [ihMamboSportModePace]]()
		mSportsModeCalorie		= [ String : [ihMamboCalories]]()
		mSportsModeHR			= [ String : [ihMamboHR]]()
		mSportsModeRunningOld	= [ihMamboSportModeDataRunning]()
		mSportsModeSwimming		= [ihMamboSportModeDataSwimming]()
		mSportsModeCycling		= [ihMamboSportModeDataCycling]()
		mSportsModeOther		= [ String : [ihMamboSportModeDataOther]]()
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func build() -> [ String : String ] {
		var measurement	= [ String : String ]()
		measurement[CIKeys.type.rawValue]	= CIMeasurementType.pedometer.name

		// Build daily dictionary entry
		if let measurements = mDaily {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Daily"] = jsonString
					}
				}
				catch { log.e ("Cannot encode daily data") }
			}
		}

		// Build hourly dictionary entry
		if let measurements = mHourly {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Hourly"] = jsonString
					}
				}
				catch { log.e ("Cannot encode hourly data") }
			}
		}

		// Build HR dictionary entry
		if let measurements = mHR {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement[CIKeys.heart_rate.rawValue] = jsonString
					}
				}
				catch { log.e ("Cannot encode HR data") }
			}
		}

		// Build Run HR dictionary entry
		if let measurements = mRunHR {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Run Heart Rate"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Run HR data") }
			}
		}

		// Build sleep dictionary entry
		if let measurements = mNightTime {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Sleep"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Sleep data") }
			}
		}

		// Build run calories dictionary entry
		if let measurements = mCalories {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Run Calories"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Run Calories data") }
			}
		}
		
		// Build HR intervals dictionary entry
		if let measurements = mHRIntervals {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["HR Intervals"] = jsonString
					}
				}
				catch { log.e ("Cannot encode HR Intervals data") }
			}
		}

		// Build Running State dictionary entry
		if let measurements = mRunningState {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Running State"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Running State data") }
			}
		}

		// Build sports mode running old dictionary entry
		if let measurements = mSportsModeRunningOld {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Sport Mode Running (Old)"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Sports Mode Running (Old)) data") }
			}
		}

		// Build sports mode swimming dictionary entry
		if let measurements = mSportsModeSwimming {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Sport Mode Swimming"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Sports Mode Swimming data") }
			}
		}

		// Build sports mode cycling dictionary entry
		if let measurements = mSportsModeCycling {
			if (measurements.count > 0) {
				do {
					let jsonMeasurement	= try JSONEncoder().encode(measurements)
					if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
						measurement["Sport Mode Cycling"] = jsonString
					}
				}
				catch { log.e ("Cannot encode Sports Mode Cycling data") }
			}
		}

		// Build sports mode pace dictionary entry
		if let dictionary = mSportsModePace {
			if (dictionary.count > 0) {
				for (type, measurements) in dictionary {
					do {
						let jsonMeasurement	= try JSONEncoder().encode(measurements)
						if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
							measurement["\(type) Pace"] = jsonString
						}
					}
					catch { log.e ("Cannot encode Sports mode pace data for \(type)") }
				}
			}
		}

		// Build sports mode pace dictionary entry
		if let dictionary = mSportsModeCalorie {
			if (dictionary.count > 0) {
				for (type, measurements) in dictionary {
					do {
						let jsonMeasurement	= try JSONEncoder().encode(measurements)
						if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
							measurement["\(type) Calories"] = jsonString
						}
					}
					catch { log.e ("Cannot encode Sports mode calorie data for \(type)") }
				}
			}
		}

		// Build sports mode pace dictionary entry
		if let dictionary = mSportsModeHR {
			if (dictionary.count > 0) {
				for (type, measurements) in dictionary {
					do {
						let jsonMeasurement	= try JSONEncoder().encode(measurements)
						if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
							measurement["\(type) Heart Rate"] = jsonString
						}
					}
					catch { log.e ("Cannot encode Sports mode heart rate data for \(type)") }
				}
			}
		}

		// Build sports mode other dictionary entry
		if let dictionary = mSportsModeOther {
			if (dictionary.count > 0) {
				for (type, measurements) in dictionary {
					do {
						let jsonMeasurement	= try JSONEncoder().encode(measurements)
						if let jsonString = String(data: jsonMeasurement, encoding: .utf8) {
							measurement["Sports Mode Data \(type)"] = jsonString
						}
					}
					catch { log.e ("Cannot encode Sports mode data for \(type)") }
				}
			}
		}
		
		return (measurement)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	//func parse(header: Data?, command: ihMamboUtilities.commands?, package: Data?) -> Data {
	func parse(_ notificationPackage: ihMambo2NotificationPackage?) -> Data? {
		if let header = notificationPackage?.header, let command = notificationPackage?.command, let package = notificationPackage?.package, let sequenceOK = notificationPackage?.sequenceOK {
			let response = ihMamboUtilities.createDataResponse(header, command, sequenceOK)
			
			switch (command) {
			case .nightime_data:	mNightTime?.append(contentsOf: parseNighttimeData(package))
			case .heart_rate_data:	mHR?.append(contentsOf: parseHeartRateData(package))
			case .daytime_data:		mDaily?.append(contentsOf: parseDaytimeData(package))
			case .hourly_data:		mHourly?.append(contentsOf: parseDaytimeData(package))
			case .run_hr:			mRunHR?.append(contentsOf: parseHeartRateData(package))
			case .run_calories:		mCalories?.append(contentsOf: parseCalorieData(package))
			case .hr_intervals:		mHRIntervals?.append(parseHRIntervalsData(package))
			case .running_data:		mRunningState?.append(parseRunningState(package))
			case .sports_mode_pace:
				let (type, samples) = parseSportsModePaceData(package)
				if let dictionary = mSportsModePace {
					if (dictionary[type] == nil) {
						mSportsModePace?[type] = samples
					}
					else {
						var all_samples	= dictionary[type]
						all_samples?.append(contentsOf: samples)
						mSportsModePace?[type]	= all_samples
					}
				}
			case .sports_mode_calories:
				let (type, samples) = parseSportsModeCalorieData(package)
				if let dictionary = mSportsModeCalorie {
					if (dictionary[type] == nil) {
						mSportsModeCalorie?[type] = samples
					}
					else {
						var all_samples	= dictionary[type]
						all_samples?.append(contentsOf: samples)
						mSportsModeCalorie?[type]	= all_samples
					}
				}
			case .sports_mode_hr:
				let (type, samples) = parseSportsModeHeartRateData(package)
				if let dictionary = mSportsModeHR {
					if (dictionary[type] == nil) {
						mSportsModeHR?[type] = samples
					}
					else {
						var all_samples	= dictionary[type]
						all_samples?.append(contentsOf: samples)
						mSportsModeHR?[type]	= all_samples
					}
				}
			case .sports_mode_data:
				let (valid, type, sample_running_old, sample_cycling, sample_swimming, sample_other) = parseSportsModeData(package)
				if (valid == true) {
					if let sample = sample_running_old	{ mSportsModeRunningOld?.append(sample)	}
					if let sample = sample_swimming		{ mSportsModeSwimming?.append(sample)	}
					if let sample = sample_cycling		{ mSportsModeCycling?.append(sample)	}
					if let sample = sample_other		{
						if let dictionary = mSportsModeOther {
							if (dictionary[type] == nil) {
								var all_samples	= [ihMamboSportModeDataOther]()
								all_samples.append(sample)
								mSportsModeOther?[type] = all_samples
							}
							else {
								var all_samples	= dictionary[type]
								all_samples?.append(sample)
								mSportsModeOther?[type]	= all_samples
							}
						}
					}
				}
			case .unknown:					log.e ("Should not have received this package: \(command)")
			case .login:					log.e ("Should not have received this package: \(command)")
			case .login_response:			log.e ("Should not have received this package: \(command)")
			case .dev_user_information:		log.e ("Should not have received this package: \(command)")
			case .heart_rate_push:			log.e ("Should not have received this package: \(command)")
			case .exercise_heart_rate_push:	log.e ("Should not have received this package: \(command)")
			}
			
			return (response)
		}
		
		return (Data())
		
	}
}
