//
//  ptsUtilities.swift
//  pts_encryption
//
//  Created by Joseph A. Bennett on 1/21/20.
//  Copyright © 2020 Planet Barter. All rights reserved.
//

import Foundation

class ptsUtilities {
	internal var CUSTOMERKEY		= [ UInt32(0x718fa332), UInt32(0xF3C2F892), UInt32(0x9b578a23), UInt32(0xB7C8FE01) ]
	internal var CIPHERDELTA 		= UInt32(0x9E3779B9)
	internal var CUSTOMERTOMETER	= UInt32(0x98D4CF97)
	internal var METERTOCUSTOMER	= UInt32(0x88D4CF97)
	internal var NUM_ROUNDS			= 64
	internal var MAGIC_NUMBER		= Int(0x0000D3B1)
	internal var HOST_SERIALNUM		= 1
	
	internal var mSerialNumber		: Int!
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public enum packetType	: Int {
		case requestSerialNumber	= 3
		case requestDeviceHistory 	= 7
		case requestDeviceStatus	= 8
		case deviceStatus			= 9
		case audibleTone			= 10
		case retryRequest			= 12
		case powerDown				= 13
		case dockTestResult			= 14
		case serialNumber			= 15
		case setDateTime			= 16
		case error					= 17
		case unknown				= 99
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public enum parameterType	: Int {
		case voltage				= 0
		case date_time				= 2
		case unknown				= 99
	}
	
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public enum errorType		: Int {
		case deviceShutDown			= 0x00
		case strange				= 0x07
		case batteryBelowRange		= 0x42
		case rtcFailure				= 0x43
		case rtcNotSet				= 0x44
		case fiveVRailTooHigh		= 0x46
		case fiveVRailTooLow		= 0x4c
		case internalMemoryError	= 0x52
		case configurationDataError	= 0x53
		case systemClockFailure		= 0x59
		case unknown				= 0xff
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func twoWordsFrom8Bytes(_ bytes: Data, _ offset: Int) -> [Int] {
		var words	= [Int]()
		
		words.append (oneWordFrom4Bytes(bytes, offset))
		words.append (oneWordFrom4Bytes(bytes, offset + 4))
		
		return (words);
	}
	
	internal func byteToLong(_ byte : UInt8) -> Int { return (Int(byte & 0xff)) }
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func oneWordFrom4Bytes(_ bytes: Data, _ offset: Int) -> Int {
		let result = (byteToLong(bytes[0 + offset]) | (byteToLong(bytes[1 + offset]) << 8) | (byteToLong(bytes[2 + offset]) << 16)) | (byteToLong(bytes[3 + offset]) << 24)
		return (result)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func fourBytesFromWord(_ word: Int) -> Data {
		var buffer = Data()
		
		buffer.append(UInt8((word >> 0) & 0xFF))
		buffer.append(UInt8((word >> 8) & 0xFF))
		buffer.append(UInt8((word >> 16) & 0xFF))
		buffer.append(UInt8((word >> 24) & 0xFF))
		
		return (buffer)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func fourBytesFromWord(_ word: UInt32) -> Data {
		return fourBytesFromWord(Int(word))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func twoBytesFromWord(_ word: Int) -> Data {
		var buffer = Data()
		
		buffer.append(UInt8((word >> 0) & 0xFF))
		buffer.append(UInt8((word >> 8) & 0xFF))
		
		return (buffer)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mCommandHeader(_ command: packetType) -> Data {
		var buffer = Data()
		
		buffer.append(fourBytesFromWord(command.rawValue))
		buffer.append(fourBytesFromWord(HOST_SERIALNUM))
		
		return (buffer);
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func makeInt(_ data: Data) -> Int {
		let byte0	= Int(data[0])
		let byte1	= Int(data[1])
		let byte2	= Int(data[2])
		let byte3	= Int(data[3])
		
		return ((byte3 << 24) | (byte2 << 16) | (byte1 << 8) | (byte0))
	}
	
	internal func byteRepresentation(_ data: Data) -> String {
		let result = data.reduce(into: "") { $0 += String(format: "%.2X-", $1) }
		let final = String(result.dropLast())
		return (final)
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	init() {
		self.mSerialNumber = 0;
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setSerialNumber(_ serialNumber: Int) {
		self.mSerialNumber = serialNumber
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func getPacketType(_ bytes: Data) -> packetType {
		let typeBytes	= bytes.subdata(in: Range(NSMakeRange(0, 4))!)
		let value = self.makeInt(typeBytes)
		if let type = packetType(rawValue: value) { return type }
		return(packetType.unknown)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func getParameterType(_ bytes: Data) -> parameterType {
		let typeBytes	= bytes.subdata(in: Range(NSMakeRange(8, 4))!)
		let value = self.makeInt(typeBytes)
		if let type = parameterType(rawValue: value) { return type }
		return(parameterType.unknown)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mEncrypt(_ buffer: Data, _ identifier: UInt32) -> Data {
		let original_length	= buffer.count
		var outputLength	= original_length
		
		// Length should be a multiple of 8 bytes.  If not, extend the packet to make it so by padding with zeros.
		while ((outputLength % 8) != 0) {
			outputLength = outputLength + 1
		}
		outputLength = outputLength + 24	// Add space for protocol
		
		//print ("buffer: \(byteRepresentation(buffer))")
		
		var outBuffer	= Data()
		
		// Now fill in serial number and fill unused bytes with 0
		outBuffer.append(twoBytesFromWord(MAGIC_NUMBER))	// Magic start of packet marker
		outBuffer.append(twoBytesFromWord(outputLength))	//
		outBuffer.append(fourBytesFromWord(mSerialNumber))
		outBuffer.append(fourBytesFromWord(identifier))
		outBuffer.append(twoBytesFromWord(buffer.count))	//
		
		// Fill in unused bytes with zero.
		outBuffer.append(UInt8(0x00))
		outBuffer.append(UInt8(0x00))
		
		outBuffer.append(buffer)
		
		let currentLength	= outBuffer.count
		for _ in currentLength ..< outputLength - 8 { outBuffer.append(UInt8(0x00)) }
		outBuffer.append(fourBytesFromWord(identifier))
		for _ in 0 ..< 4 { outBuffer.append(UInt8(0x00)) }
		
		var encryption_chain = [UInt32]()
		encryption_chain.append(UInt32(oneWordFrom4Bytes(outBuffer, 0)))
		encryption_chain.append(UInt32(oneWordFrom4Bytes(outBuffer, 4)))
		
		// Encrypt the packet in place here.
		for i in stride(from: 8, to: outBuffer.count, by: 8) {
			var originalWords = [UInt32]()
			var dataWords = [UInt32]()
			
			originalWords.append(UInt32(oneWordFrom4Bytes(outBuffer, i)))
			originalWords.append(UInt32(oneWordFrom4Bytes(outBuffer, i + 4)))
			
			dataWords.append(originalWords[0])
			dataWords.append(originalWords[1])
			
			dataWords[0] = dataWords[0] ^ encryption_chain[0]
			dataWords[1] = dataWords[1] ^ encryption_chain[1]
			
			dataWords = mEncipher(v: dataWords, key: CUSTOMERKEY)
			
			encryption_chain[0] = dataWords[0] ^ originalWords[0]
			encryption_chain[1] = dataWords[1] ^ originalWords[1]
			
			//Log.v (TAG, "Result: " + encryption_chain[0] + " , " + encryption_chain[1]);
			
			let replaceData0 = fourBytesFromWord(dataWords[0])
			let replaceData1 = fourBytesFromWord(dataWords[1])
			
			outBuffer.replaceSubrange(Range(NSMakeRange(i + 0, 4))!, with: replaceData0)
			outBuffer.replaceSubrange(Range(NSMakeRange(i + 4, 4))!, with: replaceData1)
		}
		
		return (outBuffer)
	}
	
	internal func mEncipher(v: [UInt32], key: [UInt32]) -> [UInt32] {
		var v0		= UInt32(v[0])
		var v1		= UInt32(v[1])
		var sum		= UInt32(0)
		let delta	= UInt32(0x9E3779B9)
		
		for _ in 0 ..< NUM_ROUNDS {
			let xor_l_0 = UInt32((((Int64(v1) << 4) ^ (Int64(v1) >> 5)) + Int64(v1)) & Int64(0xffffffff))
			let xor_r_0 = UInt32((Int64(sum) + Int64(key[Int(sum & 3)])) & Int64(0xffffffff))
			let xor_a_0 = UInt32(Int64(xor_l_0 ^ xor_r_0) & Int64(0xffffffff))
			v0			= UInt32((Int64(v0) + Int64(xor_a_0)) & Int64(0xffffffff))
			
			sum			= UInt32((Int64(sum) + Int64(delta)) & Int64(0xffffffff))
			
			let xor_l_1 = UInt32((((Int64(v0) << 4) ^ (Int64(v0) >> 5)) + Int64(v0)) & Int64(0xffffffff))
			let xor_r_1 = UInt32((Int64(sum) + Int64(key[Int((sum >> 11) & 3)])) & Int64(0xffffffff))
			let xor_a_1 = UInt32(Int64(xor_l_1 ^ xor_r_1) & Int64(0xffffffff))
			v1			= UInt32((Int64(v1) + Int64(xor_a_1)) & Int64(0xffffffff))
		}
		
		var returnVal	= [UInt32]()
		returnVal.append(v0)
		returnVal.append(v1)
		
		return (returnVal)
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func decryptCommand(_ buffer: Data) -> (Int, Data)  { return mDecrypt(buffer, CUSTOMERTOMETER) }
	func decryptResponse(_ buffer: Data) -> (Int, Data) { return mDecrypt(buffer, METERTOCUSTOMER) }
	
	internal func mDecrypt(_ buffer: Data, _ identifier: UInt32) -> (Int, Data) {
		if (buffer.count < 32) { return (2, Data()) }
		
		var encryption_chain	= [UInt32]()
		encryption_chain.append(UInt32(oneWordFrom4Bytes(buffer, 0)))
		encryption_chain.append(UInt32(oneWordFrom4Bytes(buffer, 4)))
		
		var decrypt_temp		= [UInt32]()
		decrypt_temp.append(UInt32(oneWordFrom4Bytes(buffer,  8)))
		decrypt_temp.append(UInt32(oneWordFrom4Bytes(buffer, 12)))

		decrypt_temp = mDecipher(v: decrypt_temp, key: CUSTOMERKEY)

		for i in 0 ..< 2 {
			decrypt_temp[i] = UInt32((Int64(decrypt_temp[i]) ^ Int64(encryption_chain[i])) & Int64(0xffffffff))
		}
		
		if (UInt32(decrypt_temp[0]) != UInt32(identifier)) {
			return (1, Data())
		}
		
		// First identifier matches.  Get length. 16 bit little endian
		let embeddedLength = Int((decrypt_temp[1] & 0xFFFF))
		
		if (embeddedLength > 240 || (buffer.count - 24 > 240)) { // - 24 to get rid of the beginning and end encryption wrappers)
			return (2, Data())
		}
		
		// Length looks OK.  Copy all of the data back 16 bytes and mDecrypt it.
		let tempTwo32s = twoWordsFrom8Bytes(buffer, 8);
		encryption_chain[0] = UInt32(tempTwo32s[0] ^ Int(decrypt_temp[0]))
		encryption_chain[1] = UInt32(tempTwo32s[1] ^ Int(decrypt_temp[1]))
		
		var tempBuffer	= Data()
		for i in 16 ..< buffer.count { tempBuffer.append(buffer[i]) }
		
		// This implies something incredibly wrong with the data that was returned
		while ((tempBuffer.count % 8) != 0) { tempBuffer.append(0x00) }
		
		for j in stride(from: 0, to: tempBuffer.count, by: 8) {
			decrypt_temp[0] = UInt32(oneWordFrom4Bytes(tempBuffer, j + 0))
			decrypt_temp[1] = UInt32(oneWordFrom4Bytes(tempBuffer, j + 4))

			decrypt_temp = mDecipher(v: decrypt_temp, key: CUSTOMERKEY)
			
			for i in 0 ..< 2 {
				decrypt_temp[i] = UInt32((Int64(encryption_chain[i]) ^ Int64(decrypt_temp[i])) & Int64(0xffffffff))
			}

			var tempTwo32s	= [UInt32]()
			tempTwo32s.append(UInt32(oneWordFrom4Bytes(tempBuffer, j + 0)))
			tempTwo32s.append(UInt32(oneWordFrom4Bytes(tempBuffer, j + 4)))
			
			encryption_chain[0] = tempTwo32s[0] ^ decrypt_temp[0]
			encryption_chain[1] = tempTwo32s[1] ^ decrypt_temp[1]

			let replaceData0 = fourBytesFromWord(decrypt_temp[0])
			let replaceData1 = fourBytesFromWord(decrypt_temp[1])

			tempBuffer.replaceSubrange(Range(NSMakeRange(j + 0, 4))!, with: replaceData0)
			tempBuffer.replaceSubrange(Range(NSMakeRange(j + 4, 4))!, with: replaceData1)
		}
		
		var outBuffer	= Data()
		for i in 0 ..< embeddedLength {
			// If the length doesn't match, this again implies something wrong with the data
			if (i < tempBuffer.count) { outBuffer.append(tempBuffer[i]) }
		}
		
		return (0, outBuffer)
	}
	
	internal func mDecipher(v: [UInt32], key: [UInt32]) -> [UInt32] {
		var result	= [UInt32]()
		
		var v0	= v[0]
		var v1	= v[1]
		var sum	= UInt32((Int64(CIPHERDELTA) * Int64(NUM_ROUNDS)) & Int64(0xffffffff))
		
		for _ in 0 ..< NUM_ROUNDS {
			
			//v1 -= (((v0 << 4) ^ (v0 >> 5)) + v0) ^ (sum + key[(sum >> 11) & 3]);
			let v1_xor_l = UInt32((((Int64(v0) << 4) ^ (Int64(v0) >> 5)) + Int64(v0)) & Int64(0xffffffff))
			let v1_xor_r = UInt32((Int64(sum) + Int64(key[Int((sum >> 11) & 3)])) & Int64(0xffffffff))
			let v1_adder = UInt32((Int64(v1_xor_l) ^ Int64(v1_xor_r)) & Int64(0xffffffff))
			v1 = UInt32((Int64(v1) - Int64(v1_adder)) & Int64(0xffffffff))
			
			sum = UInt32((Int64(sum) - Int64(CIPHERDELTA)) & Int64(0xffffffff))
			
			//v0 -= (((v1 << 4) ^ (v1 >> 5)) + v1) ^ (sum + key[sum & 3]);
			let v0_xor_l = UInt32((((Int64(v1) << 4) ^ (Int64(v1) >> 5)) + Int64(v1)) & Int64(0xffffffff))
			let v0_xor_r = UInt32((Int64(sum) + Int64(key[Int(sum & 3)])) & Int64(0xffffffff))
			let v0_adder = UInt32((Int64(v0_xor_l) ^ Int64(v0_xor_r)) & Int64(0xffffffff))
			v0 = UInt32((Int64(v0) - Int64(v0_adder)) & Int64(0xffffffff))
			
		}
		
		result.append(v0)
		result.append(v1)
		
		return (result)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func updateEpoch(_ epoch: Int) -> Data {
		var buffer	= Data()
		
		let date = Date(timeIntervalSince1970: TimeInterval(epoch))
		
		let calendar = Calendar.current
		
		buffer.append(mCommandHeader(packetType.setDateTime))
		
		buffer.append(twoBytesFromWord(calendar.component(.year, from: date)))
		buffer.append(UInt8(calendar.component(.month, from: date)))
		buffer.append(UInt8(calendar.component(.day, from: date)))
		buffer.append(UInt8(calendar.component(.hour, from: date)))
		buffer.append(UInt8(calendar.component(.minute, from: date)))
		buffer.append(UInt8(calendar.component(.second, from: date)))
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func shutdown(_ milliseconds: Int) -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.powerDown))
		buffer.append(twoBytesFromWord(milliseconds));
		buffer.append(UInt8(0x00))
		buffer.append(UInt8(0x00))
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func setRetryTiming(_ milliseconds: Int) -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.retryRequest))
		buffer.append(twoBytesFromWord(milliseconds))
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getSerialNumber() -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.requestSerialNumber))
		
		return (mEncrypt(buffer, CUSTOMERTOMETER));
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func playSingleTone(frequencyHz: Int, milliseconds: Int) -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.audibleTone))
		buffer.append((UInt8(0x01)))
		buffer.append(twoBytesFromWord(frequencyHz))
		buffer.append(twoBytesFromWord(milliseconds))
		
		for _ in buffer.count ..< 31 { buffer.append(UInt8(0x00)) }
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func playMultipleTones() -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.audibleTone))
		buffer.append(UInt8(0x08))					// 8 tones
		
		for _ in 0..<2 {
			buffer.append(twoBytesFromWord(1046))	// C
			buffer.append(twoBytesFromWord(250))
			
			buffer.append(twoBytesFromWord(1174))	// D
			buffer.append(twoBytesFromWord(250))
		}
			
		for _ in 0..<2 {
			buffer.append(twoBytesFromWord(1318))	// E
			buffer.append(twoBytesFromWord(250))
			
			buffer.append(twoBytesFromWord(1046))	// C
			buffer.append(twoBytesFromWord(250))
		}
			
			//buffer.append(twoBytesFromWord(1397))	// Tone 4*i (F)
			//buffer.append(twoBytesFromWord(125))
		//}
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getHistory() -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.requestDeviceHistory));
		buffer.append(UInt8(0x01))				// First panel index to send
		buffer.append(UInt8(0xff))				// Maximum number of panels to send
		buffer.append(twoBytesFromWord(0x0000))	// First panel to send
		buffer.append(twoBytesFromWord(0xffff))	// Maximum panel entries to send.
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mGetParameter(_ parameter: parameterType) -> Data {
		var buffer	= Data()
		
		buffer.append(mCommandHeader(packetType.requestDeviceStatus))
		buffer.append(fourBytesFromWord(parameter.rawValue))
		
		return(mEncrypt(buffer, CUSTOMERTOMETER))
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func getVoltage() -> Data	{ return (mGetParameter(parameterType.voltage))		}
	func getDateTime() -> Data	{ return (mGetParameter(parameterType.date_time))	}
	
}
