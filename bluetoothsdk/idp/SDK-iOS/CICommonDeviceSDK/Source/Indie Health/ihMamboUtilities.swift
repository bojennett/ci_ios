//
//  ihMamboUtilities.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 6/2/20.
//  Copyright © 2020 Care Innovations. All rights reserved.
//

import Foundation

struct ihMamboUtilities {
	
	enum commands: UInt8 {
		case unknown					= 0x00
		case login						= 0xda
		case login_response				= 0x01
		case dev_user_information		= 0x50
		case daytime_data				= 0x51
		case nightime_data				= 0x52
		case heart_rate_data			= 0x53
		case hourly_data				= 0x57
		case running_data				= 0x72
		case run_hr						= 0x73
		case hr_intervals				= 0x75
		case run_calories				= 0x7f
		case heart_rate_push			= 0x76
		case exercise_heart_rate_push	= 0x6d
		case sports_mode_data			= 0xe2
		case sports_mode_pace			= 0xe4
		case sports_mode_hr				= 0xe5
		case sports_mode_calories		= 0xe6
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum sport_modes: UInt8 {
		case unspecified				= 0x00
		case running_old				= 0x01
		case walking					= 0x02
		case cycling					= 0x03
		case swimming					= 0x04
		case strength_training			= 0x05
		case running_new				= 0x06
		case treadmill					= 0x07
		case elliptical					= 0x08
		case aerobics					= 0x09
		case basketball					= 0x0a
		case football					= 0x0b
		case badminton					= 0x0c
		case volleyball					= 0x0d
		case ping_pong					= 0x0e
		case yoga						= 0x0f
		case gaming						= 0x10
		case aerobic_ability_test_12	= 0x11
		case aerobic_ability_test_6		= 0x12
		case dance						= 0x13
		case tai_chi					= 0x14
		
		//--------------------------------------------------------------------------------
		//
		//
		//
		//--------------------------------------------------------------------------------
		var title: String {
			switch self {
			case .unspecified				: return ("Unspecified")
			case .running_old				: return ("Running (old)")
			case .walking					: return ("Walking")
			case .cycling					: return ("Cycling")
			case .swimming					: return ("Swimming")
			case .strength_training			: return ("Strength Training")
			case .running_new				: return ("Running (new)")
			case .treadmill					: return ("Treadmill")
			case .elliptical				: return ("Elliptical")
			case .aerobics					: return ("Aerobics")
			case .basketball				: return ("Basketball")
			case .football					: return ("Football")
			case .badminton					: return ("Badminton")
			case .volleyball				: return ("Volleyball")
			case .ping_pong					: return ("Ping-Pong")
			case .yoga						: return ("Yoga")
			case .gaming					: return ("Gaming")
			case .aerobic_ability_test_12	: return ("Aerobic ability test 12 minutes run")
			case .aerobic_ability_test_6	: return ("Aerobic ability test 6 minutes walk")
			case .dance						: return ("Fitness Dance")
			case .tai_chi					: return ("Tai Chi")
			}
		}
	}

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum sub_sport_modes: UInt8 {
		case manual						= 0x00
		case detected					= 0x01
		
		var title: String {
			switch self {
			case .manual	: return "(Manual)"
			case .detected	: return "(Detected)"
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum timeZones: Int {
		case gmtMinus12					= -12
		case gmtMinus11					= -11
		case gmtMinus10					= -10
		case gmtMinus9					= -9
		case gmtMinus8					= -8
		case gmtMinus7					= -7
		case gmtMinus6					= -6
		case gmtMinus5					= -5
		case gmtMinus4					= -4
		case gmtMinus3					= -3
		case gmtMinus2					= -2
		case gmtMinus1					= -1
		case gmt						= 0
		case gmtPlus1					= 1
		case gmtPlus2					= 2
		case gmtPlus3					= 3
		case gmtPlus4					= 4
		case gmtPlus5					= 5
		case gmtPlus6					= 6
		case gmtPlus7					= 7
		case gmtPlus8					= 8
		case gmtPlus9					= 9
		case gmtPlus10					= 10
		case gmtPlus11					= 11
		case gmtPlus12					= 12
		case gmtPlus13					= 13
		case gmtPlus14					= 14
		
		var device_code: UInt8 {
			switch (self) {
			case .gmtMinus12			: return(0x00)
			case .gmtMinus11			: return(0x04)
			case .gmtMinus10			: return(0x08)
			case .gmtMinus9				: return(0x0c)
			case .gmtMinus8				: return(0x10)
			case .gmtMinus7				: return(0x14)
			case .gmtMinus6				: return(0x18)
			case .gmtMinus5				: return(0x1c)
			case .gmtMinus4				: return(0x20)
			case .gmtMinus3				: return(0x24)
			case .gmtMinus2				: return(0x28)
			case .gmtMinus1				: return(0x2c)
			case .gmt					: return(0x30)
			case .gmtPlus1				: return(0x34)
			case .gmtPlus2				: return(0x38)
			case .gmtPlus3				: return(0x3c)
			case .gmtPlus4				: return(0x40)
			case .gmtPlus5				: return(0x44)
			case .gmtPlus6				: return(0x48)
			case .gmtPlus7				: return(0x4c)
			case .gmtPlus8				: return(0x50)
			case .gmtPlus9				: return(0x54)
			case .gmtPlus10				: return(0x58)
			case .gmtPlus11				: return(0x5c)
			case .gmtPlus12				: return(0x60)
			case .gmtPlus13				: return(0x64)
			case .gmtPlus14				: return(0x68)
			}
		}
	}

	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	enum sport_type {
		case none
		case running_old
		case cycling
		case swimming
		case other
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    internal static var crc_table: [UInt32] = {
        (0...255).map { i -> UInt32 in
            (0..<8).reduce(UInt32(i), { c, _ in
                (c % 2 == 0) ? (c >> 1) : (0xEDB88320 ^ (c >> 1))
            })
        }
    }()


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
    internal static func crc32(bytes: [UInt8]) -> UInt32 {
		var crc	= UInt32(0);
		for thisByte in bytes {
			crc = (crc_table[Int((UInt32(crc) ^ UInt32(thisByte))) & 0xff]) ^ (crc >> 8)
		}
		
		return (crc)
    }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func crc32(data: Data) -> UInt32 {
		return crc32(bytes: [UInt8](data))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func parseLogin1(_ data: Data) {
		log.v ("0x\(ciUtilities.hexStringFrom(data))")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func parseLogin2(_ data: Data) {
		log.v ("0x\(ciUtilities.hexStringFrom(data))")
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Determine if this is the start of frame or some internal frame
	//
	//--------------------------------------------------------------------------------
	static func isStartFrame(_ value: Data) -> Bool {
		if ((value[0] & 0x80) != 0) { return (true) }
		return (false)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func getPackageHeader(_ value: Data) -> Data {
		return (value.subdata(in: Range(0...1)))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func getPackageData(_ value: Data) -> Data {
		if (isStartFrame(value)) {
			return(value.subdata(in: Range(4...(value.count - 1))))
		}
		return (value.subdata(in: Range(1...(value.count - 1))))
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal static func createHeader(_ sequence: Data?, _ command: commands, ofSize size: Int) -> Data {
		var header		= Data()
		
		if let sequence = sequence {
			header.append(sequence)
		}
		else {
			header.append(0x80)
			header.append(command.rawValue)
		}
		header.append(UInt8(size))
		header.append(0x01)	// Frame number?
		
		return (header)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func createLoginResponse() -> Data {
		var packet		= Data()
		var data		= Data()

		packet.append(0xAA)	// Version, byte 0
		packet.append(0x01)	// Version, byte 1
		packet.append(0x01)	// OK
		packet.append(ciUtilities.toBigEndianData(Int(Date().timeIntervalSince1970)))		// 4 byte time stamp

		// Add the timezone - figure out our timezone and get the right encoding
		let seconds = TimeZone.current.secondsFromGMT()
		let hours = seconds / 3600
		
		if let tz = timeZones(rawValue: hours) {
			packet.append(tz.device_code)
		}
		else {
			packet.append(timeZones.gmt.device_code)	// Couldn't find it - use GMT/UTCZ
		}
		
		packet.append(0x01)	// iOS
		packet.append(ciUtilities.toBigEndianData(crc32(data: packet)))
		
		var sequence	= Data()
		sequence.append(0x80)
		sequence.append(0x01)

		let header		= createHeader(sequence, commands.login_response, ofSize: packet.count)
		
		data.append(header)
		data.append(packet)

		return (data)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func createUserInformationPackage(_ header: Data?, weight: Double, height: Double, target: Double, targetState: CITargetState) -> (Data, Data) {
		var header0		= Data()
		var packet0		= Data()
		var data0		= Data()
		
		var header1		= Data()
		var packet1		= Data()
		var data1		= Data()
		
		if let header = header {
			log.e ("BTW, the header I gave was: \(ciUtilities.hexStringFrom(header))")
			header0.append(header[0])
			header0.append(header[1])
		}
		else {
			header0.append(0x80)
			header0.append(0x03)
		}
		header0.append(0x22)	// Length = 34, which is 30 + 4 byte CRC
		header0.append(0x01)	// Frame number
		
		packet0.append(0xAA)	// Version, byte 0
		packet0.append(0x01)	// Version, byte 1
		packet0.append(commands.dev_user_information.rawValue)	// Command
		packet0.append(ciUtilities.toBigEndianData(Int(Date().timeIntervalSince1970)))		// 4 byte time stamp		
		packet0.append(contentsOf: ciUtilities.toBigEndianIEEE11703(weight))
		packet0.append(contentsOf: ciUtilities.toBigEndianIEEE11703(height))
		packet0.append(targetState.ihMamboEncoding)
		
		//log.w ("WEIGHT: \(ciUtilities.byteStringFrom(weight_bytes)) \(String(format: "%0.4f", weight)) <-> \(String(format: "%0.4f", weight_again))")
		//log.w ("HEIGHT: \(ciUtilities.byteStringFrom(height_bytes)) \(String(format: "%0.4f", height)) <-> \(String(format: "%0.4f", height_again))")

		header1.append(0x02)
		
		//packet1.append(0x00)	// Target to meet (float)
		//packet1.append(0x01)
		//packet1.append(0x11)
		//packet1.append(0x70)
		packet1.append(contentsOf: ciUtilities.toBigEndianIEEE11703(target))
		packet1.append(0x00)	// Steps "before the session"
		packet1.append(0x00)	//
		packet1.append(0x00)	//
		packet1.append(0x00)	// Delete data (0x00 = keep, 0x01 = delete)
		packet1.append(0x00)	// State of pairing (0x00 = normal, 0x01 = pairing)
		packet1.append(0x01)	// Heart Rate Switch (0x00 = off, 0x01 = on)
		packet1.append(0x00)	// Heart Rate Off Start Time
		packet1.append(0x00)	//
		packet1.append(0x00)	// Heart Rate Off End Time
		packet1.append(0x00)	//

		var packet	= Data()
		packet.append(packet0)
		packet.append(packet1)

		packet1.append(ciUtilities.toBigEndianData(crc32(data: packet)))

		log.v ("The size is: \(packet.count + packet1.count) [\(String(format: "0x%02X", packet.count + packet1.count))]")
				
		data0.append(header0)
		data0.append(packet0)

		data1.append(header1)
		data1.append(packet1)

		return (data0, data1)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func createDataResponse(_ sequence: Data?, _ command: commands?, _ sequenceOK: Bool) -> Data {
		var packet		= Data()

		packet.append(0xAA)	// Version, byte 0
		packet.append(0x01)	// Version, byte 1
		if let command = command {
			packet.append(command.rawValue)
			if (sequenceOK == true)	{ packet.append(0x01)	}	// OK
			else					{ packet.append(0x00)	}	// Not OK
		}
		else {
			packet.append(0x00)	// Unknown
			packet.append(0x00)	// Error
		}

		packet.append(ciUtilities.toBigEndianData(crc32(data: packet)))

		var header		= Data()
		if let command = command {
			header		= createHeader(sequence, command, ofSize: packet.count)
		}
		else {
			header		= createHeader(sequence, commands.unknown, ofSize: packet.count)
		}

		var data		= Data()
		data.append(header)
		data.append(packet)

		return (data)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func parseDeviceInformation(_ data: Data?) {
		if let data = data {
			log.w ("RECEIVED DATA: \(ciUtilities.hexStringFrom(data))")
			let version			= (Int(data[0]) << 8) | (Int(data[1]))	// Should be 0xAA01
			let command			= Int(data[2])	// Should be 0x50
			let macAddress		= String(format: "%02X:%02X:%02X:%02X:%02X:%02X", data[3], data[4], data[5], data[6], data[8], data[8])

			let model_bytes		= data.subdata(in: Range(9...13))
			var model			= String(format: "%02X%02X%02X%02X%02X", data[9], data[10], data[11], data[12], data[13])
			if let model_test = String(bytes: model_bytes, encoding: .utf8) { model = model_test }
			
			let sw_bytes		= data.subdata(in: Range(14...17))
			var sw				= "Unknown"
			if let sw_test = String(bytes: sw_bytes, encoding: .utf8) { sw = sw_test }
			
			let hw_bytes		= data.subdata(in: Range(18...21))
			var hw				= String(format: "%02X%02X%02X%02X%02X", data[18], data[19], data[20], data[21])
			if let hw_test = String(bytes: hw_bytes, encoding: .utf8) { hw = hw_test }
			
			let timeZone		= Int(data[22])
			let heartRateSwitch	= Int(data[23])
			let heartRateOffStartTimeUnused	= (Int(data[24]) << 8) | (Int(data[25]))
			let heartRateOffEndTimeUnused	= (Int(data[26]) << 8) | (Int(data[27]))
			let crc				= (Int(data[28]) << 24) | (Int(data[29]) << 16) | (Int(data[30]) << 8) | (Int(data[31]))
			
			//log.v ("PK: \(package_number)")
			
			log.v ("GN: \(String(format: "%04X", version)) \(String(format: "%02X", command))")
			log.v ("MA: \(macAddress)")
			log.v ("MD: \(model)")
			log.v ("SW: \(sw)")
			log.v ("HW: \(hw)")
			log.v ("TZ: \(String(format:"%02X", timeZone))")
			log.v ("HR: \(heartRateSwitch) \(String(format:"%04X", heartRateOffStartTimeUnused)) \(String(format:"%04X", heartRateOffEndTimeUnused))")
			log.v ("CC: \(String(format:"%02X", crc))")
		}
		else {
			log.e ("No data in the device information packet")
		}
	}

}
