//
//  AuthorizationKeychainManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/17/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation


class AuthorizationKeychainManager: NSObject {
	
	/**
	Retrieves the current authorization token, if it exists
	*/
	func retrieveToken() -> String? {
	
		return keychain.secretForKey(tokenKey)
	}
	
	/**
	Stores the new authorization token
	*/
	func storeToken(token: String) {
		
		keychain.setSecret(token, forKey: tokenKey)
	}
	
	/**
	Retrieves the activation identifiers, if they are exists (ie, if the device is activated)
	*/
	func retrieveActivationIdentifiers() -> ActivationIdentifiers? {
		
		return keychain.retrieveActivationIdentifiers()
	}
	
	/**
	Signs the message with the current signing identity, if it exists (ie, if the device is activated)
	*/
	func signMessage(message: String) -> String? {

		/*
		Retrieve private key of the current signing identity
		*/
		guard let privateKey = retrievePrivateKey() else {
			return nil
		}
		
		/*
		Retrieve UTF8-representation of the message
		*/
		guard var data = message.dataUsingEncoding(NSUTF8StringEncoding) else {
			return nil
		}
		
		/*
		Calculate hash of the data
		*/
		let hash = sha256(data)

		/*
		Sign the hash
		*/
		var signatureLength = SecKeyGetBlockSize(privateKey)
		var signature: [UInt8] = Array<UInt8>(count: signatureLength, repeatedValue: 0)
		let status = SecKeyRawSign(privateKey, .PKCS1SHA256, UnsafePointer(hash.bytes), hash.length, &signature, &signatureLength)

		guard signatureLength > 0 && status == noErr else {
			return nil
		}

		/*
		Convert the signature to a base64-string and return it
		*/
		data = NSData(bytes: signature, length: signatureLength)
		let result = data.base64EncodedStringWithOptions([])// data.hex() //String(bytes: signature, encoding: NSUTF8StringEncoding)

		return result
	}
	
	/**
	Calculates SHA2(256) hashes from an arbitrary data
	*/
	func sha256(data : NSData) -> NSData {
	
		var hash = [UInt8](count: Int(CC_SHA256_DIGEST_LENGTH), repeatedValue: 0)
		CC_SHA256(data.bytes, CC_LONG(data.length), &hash)
		let res = NSData(bytes: hash, length: Int(CC_SHA256_DIGEST_LENGTH))
		return res
	}
	
	/**
	Retrieves Signing Identity previously stored into keychain, if it exists
	*/
	private func retrievePrivateKey() -> SecKey? {
		
		return keychain.retrievePrivateKey()//private key is guaranteed to exist here, because we've successfully passed the activation
	}
	
	private let keychain = Keychain()
	private let tokenKey = "authorizationToken"
}
