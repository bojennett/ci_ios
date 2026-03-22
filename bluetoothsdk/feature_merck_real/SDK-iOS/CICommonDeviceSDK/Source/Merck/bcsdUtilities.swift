//
//  bcsdUtilities.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 10/13/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import CommonCrypto

struct bcsdUtilities {
	
	static var seed				: Data = Data()
	static var key				: Data = Data()
	static var rtcID			: Int = 0
	static var offset			: Int = 0
	static var rID				: String = ""
	
	static var nextRTCID		: Int = 0
	static var nextOffset		: Int = 0
	
	static private let advIV	= "7b20e5e814b24166cc621ac2a84a39eb"
	static private let mSalt	= "6abb5fca965424b2da96dcf11d5e5b11"
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Check the CRC
	//
	//--------------------------------------------------------------------------------
	static func getCRC(_ data: Data) -> UInt16 {
		var crc: UInt16 = 0xFFFF
		for byte in data {
			crc  = (crc >> 8) | (crc << 8)
			crc ^= UInt16(exactly: byte)!
			crc ^= (crc & 0xFF) >> 4
			crc ^= (crc << 8) << 4
			crc ^= ((crc & 0xFF) << 4) << 1
		}
		
		return crc.byteSwapped
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Generate a 128-bit key
	//
	//--------------------------------------------------------------------------------
	static func generateKey() -> [UInt8]? {
		var bytes = [UInt8](repeating: 0, count: 16)
		if SecRandomCopyBytes(kSecRandomDefault, 16, &bytes) == errSecSuccess{
			key = Data(bytes)
			return bytes
		}
		
		return nil
	}

	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Get the key to use in advertisements
	//
	//--------------------------------------------------------------------------------
	static func deriveAdvertisementKey(_ securityKey: Data) -> Data? {
		
		var password = self.key.bytes.map { (unsignedValue) in
			Int8(bitPattern: unsignedValue)
		}
		
		var salt			= Data(hex: mSalt).bytes
		var derivationKey	= [UInt8](repeating: 0, count: 16)
			
		CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), &password, password.count, &salt, salt.count, CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), 1024, &derivationKey, 16)
			
		return Data(derivationKey)
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Encrypt data
	//
	//--------------------------------------------------------------------------------
	static func encrypt(_ data: Data) -> Data? {
		if (self.key.isEmpty)  { log.e ("Key: Missing") }
		if (self.seed.isEmpty) { log.e ("Seed: Missing") }

		if (self.key.isEmpty || self.seed.isEmpty) { return nil }
		
		if let encryptedData = self.mCrypt(kCCEncrypt, data: data, key: self.key, seed: self.seed) {
			return (encryptedData)
		}
		
		return nil
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Decrypt data
	//
	//--------------------------------------------------------------------------------
	static func decrypt(_ data: Data) -> Data? {
		if (self.key.isEmpty)  { log.e ("Key: Missing") }
		if (self.seed.isEmpty) { log.e ("Seed: Missing") }

		if (self.key.isEmpty || self.seed.isEmpty) {
			return nil
		}
		
		if let decryptedData = self.mCrypt(kCCDecrypt, data: data, key: self.key, seed: self.seed) {
			return decryptedData
		}
	
		return nil
	}
	
	//--------------------------------------------------------------------------------
	// Function Name: advertisementDataHashCheck
	//--------------------------------------------------------------------------------
	//
	// Check the service data
	//
	//--------------------------------------------------------------------------------
	static func advertisementDataHashCheck(_ data: Data) -> Bool {
		if (self.key.isEmpty) {
			log.e ("Key: Missing")
			return false
		}
				
		let hash	= data.subdata(in: Range(0...1))
		var random	= data.subdata(in: Range(2...3))
	
		// Append bytes to this random variable for decryption
		random.append(contentsOf: Array(repeating: 0, count: 14))

		let iv		= Data(hex: advIV)
		
		if let advertisementKey = bcsdUtilities.deriveAdvertisementKey(self.key) {
			//log.v ("Key:      \(self.key.hexString)")
			//log.v ("Adv Key:  \(advertisementKey.hexString)")
			//log.v ("IV:       \(iv.hexString)")
			//log.v ("Random:   \(random.hexString)")

			if let result = self.mCrypt(kCCEncrypt, data: random, key: advertisementKey, seed: iv) {
				if ((result[0] == hash[0]) && (result[1] == hash[1])) {
					return true
				}
				else {
					log.e ("Unsuccessful hash: Data: \(result.hexString) != Hash: \(hash.hexString)")
					return false
				}
			}
		}
		else {
			log.e ("Cannot derive advertisement key")
		}


		return false
	}

	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Encrypt data
	//
	//--------------------------------------------------------------------------------
	internal static func mCrypt(_ operation: Int, data: Data, key: Data, seed: Data) -> Data? {
		
		return key.withUnsafeBytes { (keyPointer) in
			seed.withUnsafeBytes { (ivPointer) in
				data.withUnsafeBytes { (dataInPointer) -> Data? in
					var dataOutMoved: Int = 0
					let dataOutAvailable: Int = dataInPointer.count + kCCBlockSizeAES128 * 2
					let dataOut = UnsafeMutableRawPointer.allocate(byteCount: dataOutAvailable, alignment: 1)
					defer { dataOut.deallocate() }
					let status = CCCrypt(CCOperation(operation), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding), keyPointer.baseAddress, keyPointer.count, ivPointer.baseAddress, dataInPointer.baseAddress, dataInPointer.count, dataOut, dataOutAvailable, &dataOutMoved)
					
					guard status == kCCSuccess else { return nil }
					return Data(bytes: dataOut, count: dataOutMoved)
				}
			}
		}
	}



	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------

}
