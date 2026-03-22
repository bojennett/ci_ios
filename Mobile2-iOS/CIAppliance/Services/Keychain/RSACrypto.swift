//
//  RSACrypto.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 12/23/15.
//  Copyright © 2015 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import Security


class RSACrypto: NSObject {

	let publicTag = "com.careinnovations.CIAppliance.publickey".dataUsingEncoding(NSUTF8StringEncoding)!
	let privateTag = "com.careinnovations.CIAppliance.privatekey".dataUsingEncoding(NSUTF8StringEncoding)!

	override init() {
		super.init()
	}

	private let padding: SecPadding = .None
	private let keySize = NSNumber(unsignedInteger: 2048)
	
	private enum RSAError: ErrorType {
		
		case Generator(OSStatus)
//		case Encryption(OSStatus)
//		case Decryption(OSStatus)
//		case TooLarge((Int, Int))
	}
}

extension RSACrypto {
	
	/**
	Retrieves the public key as a data, creates a RSA keys pair if it doesn't exist
	*/
	func retrieveAndStorePublicKeyData() throws -> CFDataRef {
		
		return try retrieveAndStoreRSAKeyData(isPublic: true)
	}

	/**
	Retrieves the private key as a data, creates a RSA keys pair if it doesn't exist
	*/
	func retrieveAndStorePrivateKeyData() throws -> CFDataRef {
		
		return try retrieveAndStoreRSAKeyData(isPublic: false)
	}

	/**
	Retrieves the existent private key as a reference, returns nil if it doesn't exist
	*/
	func retrievePrivateKey() -> SecKey? {
		
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		var keys = [unsafeAddressOf(kSecClass), unsafeAddressOf(kSecAttrApplicationTag), unsafeAddressOf(kSecAttrKeyType), unsafeAddressOf(kSecReturnRef)]
		var values = [unsafeAddressOf(kSecClassKey), unsafeAddressOf(privateTag), unsafeAddressOf(kSecAttrKeyTypeRSA), unsafeAddressOf(kCFBooleanTrue)]
		let queryKey = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 4, &keyCallbacks, &valueCallbacks)
		
		// Get the key.
		var extractedItem: AnyObject?
		let resultCode = SecItemCopyMatching(queryKey, &extractedItem)
		
		guard let keyItem = extractedItem where resultCode == noErr else {
			
			return nil
		}
		
		let result = keyItem as! SecKey
		return result
	}
	
	private func retrieveAndStoreRSAKeyData(isPublic isPublic: Bool) throws -> CFDataRef {
		
		var resultCode = noErr
		var result: CFDataRef
		
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		var keys = [unsafeAddressOf(kSecClass), unsafeAddressOf(kSecAttrApplicationTag), unsafeAddressOf(kSecAttrKeyType), unsafeAddressOf(kSecReturnData)]
		var values = [unsafeAddressOf(kSecClassKey), unsafeAddressOf(isPublic ? publicTag : privateTag), unsafeAddressOf(kSecAttrKeyTypeRSA), unsafeAddressOf(kCFBooleanTrue)]
		let queryKey = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 4, &keyCallbacks, &valueCallbacks)
		
		// Get the key.
		var item: AnyObject?
		resultCode = SecItemCopyMatching(queryKey, &item)
		
		if(resultCode != noErr) {
			
			try generateKeyPair()
			
			/*
			Recurcively call the retrieval again after keys have been generated
			*/
			result = try retrieveAndStoreRSAKeyData(isPublic: isPublic)
		}
		else {
			
			result = item as! CFDataRef
		}
		
		return result
	}
	
	private func generateKeyPair() throws {
		
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		
		var keys = [unsafeAddressOf(kSecAttrIsPermanent), unsafeAddressOf(kSecAttrApplicationTag)]
		var values = [unsafeAddressOf(kCFBooleanTrue), unsafeAddressOf(privateTag)]
		let privateKeyAttr = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 2, &keyCallbacks, &valueCallbacks)
		
		keys = [unsafeAddressOf(kSecAttrIsPermanent), unsafeAddressOf(kSecAttrApplicationTag)]
		values = [unsafeAddressOf(kCFBooleanTrue), unsafeAddressOf(publicTag)]
		let publicKeyAttr = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 2, &keyCallbacks, &valueCallbacks)
		
		keys = [unsafeAddressOf(kSecAttrKeyType), unsafeAddressOf(kSecAttrKeySizeInBits), unsafeAddressOf(kSecPrivateKeyAttrs), unsafeAddressOf(kSecPublicKeyAttrs)]
		values = [unsafeAddressOf(kSecAttrKeyTypeRSA), unsafeAddressOf(keySize), unsafeAddressOf(privateKeyAttr), unsafeAddressOf(publicKeyAttr)]
		let keyPairAttr = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 4, &keyCallbacks, &valueCallbacks)
		
		var publicKey, privateKey: SecKey?
		let status = SecKeyGeneratePair(keyPairAttr, &publicKey, &privateKey)
		
		guard status == noErr else {throw RSAError.Generator(status)}
	}
}
