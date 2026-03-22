//
//  ciJWT.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/13/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation

struct ciJWT {
	
	//--------------------------------------------------------------------------------
	// Method Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private static func sign(_ value: String, keys: ciKeyGeneration) -> String? {
		
		let (valid, key) = keys.getPrivateKey()
		
		if (valid) {
			let data = value.data(using: .utf8)!
		 
			var error: Unmanaged<CFError>?
			guard let signedData = SecKeyCreateSignature(key, .rsaSignatureMessagePKCS1v15SHA512, data as CFData, &error) as Data? else {
				return nil
			}
		
			return (signedData.base64URLEncodedString())
		}
		
		return (nil)
	}

	//--------------------------------------------------------------------------------
	// Method Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	static func generate(keys: ciKeyGeneration, patient: CIMaestroPatient) -> String? {
		
		let jtiString	= Utilities.randomString(16)
		guard let jtiData = jtiString.data(using: .utf8) else { return (nil) }

		let header : [ String : Any ] = [
            "alg" : "RS512",
            "typ" : "JWT",
			"key" : keys.fingerprint
        ]
		
		let payload : [ String : Any ] = [
			"jti" : jtiData.base64EncodedString(options: Data.Base64EncodingOptions(rawValue: 0)),
			"iat" : Int(Date().timeIntervalSince1970 * 1000),	// milliseconds
			"cno" : patient.customerNumber,
			"pid" : patient.patientID
        ]

		guard let headerData	= (try? JSONSerialization.data(withJSONObject: header, options: [])) else { return (nil) }
		guard let payloadData	= (try? JSONSerialization.data(withJSONObject: payload, options: [])) else { return (nil) }

		let headerBase64		= headerData.base64URLEncodedString()
		let payloadBase64		= payloadData.base64URLEncodedString()
		
        let jwt 				= "\(headerBase64).\(payloadBase64)"
		
		let signature			= self.sign(jwt, keys: keys)

		if let signature = signature {
			return ("\(jwt).\(signature)")
		}
		
		return (nil)
		
	}

}
