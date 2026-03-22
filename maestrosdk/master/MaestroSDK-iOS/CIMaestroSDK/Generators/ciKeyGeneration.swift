//
//  ciKeyGeneration.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 11/12/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation

class ciKeyGeneration {
	
	var valid			: Bool
	var fingerprint		: String
	var base64Key		: String

	private var mTag	: String

	private enum publicKeyStatus {
		case notFound
		case noBase64Representation
		case otherProblem
		case found
	}
	
	//--------------------------------------------------------------------------------
	// Method Name: _generateKeyPair (private)
	//--------------------------------------------------------------------------------
	//
	// Genarates a private/public RSA key pair and stores it in the keychain
	//
	//--------------------------------------------------------------------------------
	private func _generateKeyPair() -> Bool {
		
		var privateAtrributes	= [ String : Any ]()
		privateAtrributes[kSecAttrIsPermanent as String]	= true
		privateAtrributes[kSecAttrApplicationTag as String]	= mTag.data(using: .utf8)
		
		var attributes	= [ String : Any ]()
		attributes[kSecAttrKeyType as String]		= kSecAttrKeyTypeRSA
		attributes[kSecAttrKeySizeInBits as String]	= 2048
		attributes[kSecPrivateKeyAttrs as String]	= privateAtrributes

		guard let privateKey = SecKeyCreateRandomKey(attributes as CFDictionary, nil) else {
			return (false)
		}

		if let _ = SecKeyCopyPublicKey(privateKey) {
			return (true)
		}
		else {
			gblLog.e ("The public key has a problem")
			return (false)
		}
	}
	
	//--------------------------------------------------------------------------------
	// Method Name: _getPublicKey
	//--------------------------------------------------------------------------------
	//
	// Gets the public key (if it exists), and formats it for transmission.  Also
	// generates a "fingerprint" of the public key that is used as a lookup table
	// for the server when generating the JWT
	//
	//--------------------------------------------------------------------------------
	private func _getPublicKey() -> publicKeyStatus {
		
		let getQuery : [String: Any] = [
			kSecClass as String: kSecClassKey,
			kSecAttrApplicationTag as String: mTag,
			kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
			kSecReturnRef as String: true
		]
		
		var item	: CFTypeRef?
		let status	= SecItemCopyMatching(getQuery as CFDictionary, &item)
		
		guard status == errSecSuccess else {
			return (.notFound)
		}
		let key = item as! SecKey
		
		if let publicKey = SecKeyCopyPublicKey(key) {
			var error	: Unmanaged<CFError>?
			if let cfdata = SecKeyCopyExternalRepresentation(publicKey, &error) {
				let data	= cfdata as Data
				base64Key	= data.base64EncodedString()
				fingerprint	= Utilities.sha256(data).base64URLEncodedString()
				return (.found)
			}
			
			gblLog.e ("ERROR: couldn't get Base 64 representation")
			return (.noBase64Representation)
		}
		
		gblLog.e ("ERROR: The public key has a problem")
		return (.otherProblem)
	}
	
	//--------------------------------------------------------------------------------
	// Method Name: getPrivateKey
	//--------------------------------------------------------------------------------
	//
	// Returns the private key to user for encryption
	//
	//--------------------------------------------------------------------------------
	func getPrivateKey() -> (Bool, SecKey) {
		
		let getQuery : [String: Any] = [
			kSecClass as String: kSecClassKey,
			kSecAttrApplicationTag as String: mTag,
			kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
			kSecReturnRef as String: true
		]
		
		var item	: CFTypeRef?
		let status	= SecItemCopyMatching(getQuery as CFDictionary, &item)
		
		return ((status == errSecSuccess), item as! SecKey)
	}


	//--------------------------------------------------------------------------------
	// Method Name: Constructor
	//--------------------------------------------------------------------------------
	//
	// This takes in the e-mail address used in the login, and either assigns the
	// existing key from the keychain to its properties, or generates a new private/
	// public key pair
	//
	//--------------------------------------------------------------------------------
	init(_ email: String) {
		valid				= false
		fingerprint			= ""
		base64Key			= ""

		mTag				= ""

		if let data = email.data(using: .utf8) {
			let emailBase64	= data.base64EncodedString(options: Data.Base64EncodingOptions(rawValue: 0))
			mTag				= "com.careinnovations.healthharmony.\(emailBase64)"
			
			let existsStatus		= _getPublicKey()
			switch (existsStatus) {
			case .notFound,
				 .noBase64Representation,
				 .otherProblem:
				gblLog.v ("Didn't previously exist.  Generate")
				let success = _generateKeyPair()
				if (success) {
					let newStatus	= _getPublicKey()
					switch (newStatus) {
					case .found: valid = true
					default: break
					}
				}
			case .found:
				valid = true
			}
		}
	}
}
