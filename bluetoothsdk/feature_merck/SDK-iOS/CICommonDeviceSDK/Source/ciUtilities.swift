//
//  Utilities.swift
//  CICommonDeviceSDK
//
//  Created by Joseph Bennett on 8/15/19.
//  Copyright © 2019 Care Innovations. All rights reserved.
//

import Foundation

struct ciUtilities {
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Big Endian Bytes from 16,32,64-bit values
	//
	//--------------------------------------------------------------------------------
	static func toBigEndianBytesFrom16BitValue(_ value: Int) -> Data {
		var data = Data()
		data.append(UInt8((value >> 0) & 0xff))
		data.append(UInt8((value >> 8) & 0xff))
		
		return (data)
	}
	
	static func toBigEndianBytesFrom32BitValue(_ value: Int) -> Data {
		var data = Data()
		data.append(UInt8((value >>  0) & 0xff))
		data.append(UInt8((value >>  8) & 0xff))
		data.append(UInt8((value >> 16) & 0xff))
		data.append(UInt8((value >> 24) & 0xff))
		
		return (data)
	}
	
	static func toBigEndianBytesFrom64BitValue(_ value: Int) -> Data {
		var data = Data()
		data.append(UInt8((value >>  0) & 0xff))
		data.append(UInt8((value >>  8) & 0xff))
		data.append(UInt8((value >> 16) & 0xff))
		data.append(UInt8((value >> 24) & 0xff))
		data.append(UInt8((value >> 32) & 0xff))
		data.append(UInt8((value >> 40) & 0xff))
		data.append(UInt8((value >> 48) & 0xff))
		data.append(UInt8((value >> 56) & 0xff))
		
		return (data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Big Endian UInt
	//
	//--------------------------------------------------------------------------------
	static func toBigEndianUInt16(_ data: Data) -> UInt16 {
		let byte0	= UInt16(data[0])
		let byte1	= UInt16(data[1])
		
		return ((byte0 << 8) | (byte1))
	}
	
	static func toBigEndianUInt32(_ data: Data) -> UInt32 {
		let byte0	= UInt32(data[0])
		let byte1	= UInt32(data[1])
		let byte2	= UInt32(data[2])
		let byte3	= UInt32(data[3])
		
		return ((byte0 << 24) | (byte1 << 16) | (byte2 << 8) | (byte3))
	}
	
	static func toBigEndianUInt(_ data: Data) -> UInt { return (UInt(toBigEndianUInt32(data))) }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Big Endian Int
	//
	//--------------------------------------------------------------------------------
	static func toBigEndianInt16(_ data: Data) -> Int16 {
		let byte0	= Int16(data[0])
		let byte1	= Int16(data[1])
		
		return ((byte0 << 8) | (byte1))
	}
	
	static func toBigEndianInt32(_ data: Data) -> Int32 {
		let byte0	= Int32(data[0])
		let byte1	= Int32(data[1])
		let byte2	= Int32(data[2])
		let byte3	= Int32(data[3])
		
		return ((byte0 << 24) | (byte1 << 16) | (byte2 << 8) | (byte3))
	}
	
	static func toBigEndianInt(_ data: Data) -> Int { return (Int(toBigEndianInt32(data))) }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Little Endian UInt
	//
	//--------------------------------------------------------------------------------
	static func toLittleEndianUInt16(_ data: Data) -> UInt16 {
		let byte0	= UInt16(data[0])
		let byte1	= UInt16(data[1])
		
		return ((byte1 << 8) | (byte0))
	}
	
	static func toLittleEndianUInt32(_ data: Data) -> UInt32 {
		let byte0	= UInt32(data[0])
		let byte1	= UInt32(data[1])
		let byte2	= UInt32(data[2])
		let byte3	= UInt32(data[3])
		
		return ((byte3 << 24) | (byte2 << 16) | (byte1 << 8) | (byte0))
	}
	
	static func toLittleEndianUInt(_ data: Data) -> UInt { return (UInt(toLittleEndianUInt32(data))) }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Little Endian Int
	//
	//--------------------------------------------------------------------------------
	static func toLittleEndianInt16(_ data: Data) -> Int16 {
		let byte0	= Int16(data[0])
		let byte1	= Int16(data[1])
		
		return ((byte1 << 8) | (byte0))
	}
	
	static func toLittleEndianInt32(_ data: Data) -> Int32 {
		let byte0	= Int32(data[0])
		let byte1	= Int32(data[1])
		let byte2	= Int32(data[2])
		let byte3	= Int32(data[3])
		
		return ((byte3 << 24) | (byte2 << 16) | (byte1 << 8) | (byte0))
	}
	
	static func toLittleEndianInt(_ data: Data) -> Int { return (Int(toLittleEndianInt32(data))) }
	
	static func toLittleEndianSFloat(_ data: Data) -> Double {
		var exponent	= Double(0.0)
		if ((data[1] & 0x80) != 0) { // Negative exponent.  Take ones complement, add 1, and multiply by -1
			var bits	= (data[1] & 0x70) >> 4
			bits		= (~bits & 0x07) + 1
			exponent	= -1.0 * Double(bits)
		}
		else {
			exponent	= Double((data[1] & 0x70) >> 4)
		}
		let mantissa	= Double(((UInt16(data[1] & 0x0f)) << 8) | UInt16(data[0]))
		let value		= pow(10.0, exponent) * mantissa
		
		return (value)
	}
	
	static func toBigEndianSFloat(_ data: Data) -> Double {
		var flipped	= Data()
		flipped.append(data[1])
		flipped.append(data[0])
		
		return (toLittleEndianSFloat(flipped))
		
	}
	
	static func toFloat(_ data: Data) -> Float {
		return Float(bitPattern: UInt32(bigEndian: data.withUnsafeBytes { $0.load(as: UInt32.self) }))
	}
	
	static func floatData(_ float: Float) -> Data {
		var value	= float
		var data	= Data()
		withUnsafePointer(to:&value, { (ptr: UnsafePointer) -> Void in
			data = Data( buffer: UnsafeBufferPointer(start: ptr, count: 1))
		})
		
		return (data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func toBigEndianData(_ variable: Int) -> Data {
		let byte0 = (variable & 0x000000ff)
		let byte1 = (variable & 0x0000ff00) >> 8
		let byte2 = (variable & 0x00ff0000) >> 16
		let byte3 = (Int64(variable) & 0xff000000) >> 24
		
		var output	= Data()
		output.append(UInt8(byte3))
		output.append(UInt8(byte2))
		output.append(UInt8(byte1))
		output.append(UInt8(byte0))
		
		return (output)
	}
	
	static func toBigEndianData(_ variable: UInt32) -> Data {
		return (toBigEndianData(Int(variable)))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func toLittleEndianData(_ variable: UInt16) -> Data {
		let byte0 = (variable & 0x000000ff)
		let byte1 = (variable & 0x0000ff00) >> 8
		
		var output	= Data()
		output.append(UInt8(byte0))
		output.append(UInt8(byte1))
		
		return (output)
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func toLittleEndianData(_ variable: Int) -> Data {
		let byte0 = (variable & 0x000000ff)
		let byte1 = (variable & 0x0000ff00) >> 8
		let byte2 = (variable & 0x00ff0000) >> 16
		let byte3 = (Int64(variable) & 0xff000000) >> 24
		
		var output	= Data()
		output.append(UInt8(byte0))
		output.append(UInt8(byte1))
		output.append(UInt8(byte2))
		output.append(UInt8(byte3))
		
		return (output)
	}
	
	static func toLittleEndianData(_ variable: UInt32) -> Data {
		return (toLittleEndianData(Int(variable)))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func toLittleEndianFLOAT(_ data: Data) -> Float {
		func sumBits(_ arr: [UInt8]) -> UInt64 {
			var sum : UInt64 = 0
			for (idx, val) in arr.enumerated() {
				sum = sum + (UInt64(val) << (8 * UInt64(idx)))
			}
			return sum
		}
		
		let exponentRaw = data[3]
		var exponent = Int16(exponentRaw)
		
		if exponentRaw > 0x7F {
			exponent = (Int16(exponentRaw) - 0x100)
		}
		
		let mantissa = sumBits(Array(data[0...2]))
		
		let magnitude = pow(10.0, Float32(exponent))
		let value = Float32(mantissa) * magnitude
		
		return (Float(value))
	}
	
	static func toBigEndianFLOAT(_ data: Data) -> Float {
		var flipped	= Data()
		flipped.append(data[3])
		flipped.append(data[2])
		flipped.append(data[1])
		flipped.append(data[0])
		
		return (toLittleEndianFLOAT(flipped))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func toBigEndianIEEE11703(_ value: Double) -> Data {
		var data		= Data()
		
		let mantissa	= Int(value * 100)	// Just take 2 significant digits
		
		data.append(0xFE)	// Exponent = -2
		data.append(UInt8((mantissa & 0xff0000) >> 16))
		data.append(UInt8((mantissa & 0x00ff00) >>  8))
		data.append(UInt8((mantissa & 0x0000ff) >>  0))
		
		return (data)
	}
	
	static func toLittleEndianIEEE11703(_ value: Double) -> Data {
		let bigEndian	= toBigEndianIEEE11703(value)
		
		var data		= Data()
		
		data.append(bigEndian[3])
		data.append(bigEndian[2])
		data.append(bigEndian[1])
		data.append(bigEndian[0])
		
		return (data)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func checksum(_ data: Data) -> UInt8 {
		var sum		: Int	= 0
		
		for value in data {
			sum = (sum + Int(value)) & 0xff
		}
		
		return UInt8(sum & 0xff)
	}
	
	static func checkChecksum(_ data: Data) -> Bool {
		let result	= checksum(data.subdata(in: Range(0...(data.count - 2))))
		
		return (result == data[data.count - 1])
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func uint8tobcd (_ value: UInt8) -> UInt8 {
		return ((value / 10) * 16 + (value % 10))
	}
	
	static func uint8tobcd (_ value: Int) -> UInt8 {
		return (uint8tobcd(UInt8(value)))
	}

}
