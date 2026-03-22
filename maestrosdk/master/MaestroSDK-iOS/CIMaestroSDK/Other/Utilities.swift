//
//  Utilities.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/12/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation
import CommonCrypto

struct Utilities {
	
	static func sha256(_ data: Data) -> Data {
		var hash		= [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
		data.withUnsafeBytes {
			_ = CC_SHA256($0, CC_LONG(data.count), &hash)
		}

		return (Data(hash))
	}
	
	static func randomString(_ length: Int) -> String {
		let letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
		return String((0..<length).map{ _ in letters.randomElement()! })
	}

}
