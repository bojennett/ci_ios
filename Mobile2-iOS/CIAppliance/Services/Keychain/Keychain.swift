//
//  Keychain.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

typealias ActivationIdentifiers = (customerId: Int, patientId: String, deviceId: String)

class Keychain : NSObject {

	/**
	Retrieves Signing Identity previously stored into keychain, if it exists
	*/
	func retrieveIdentity() -> SecIdentity? {
		
		/*
		Retrieve signing identity from Keychain
		*/
		let privateTag = crypto.privateTag

		var keys = [unsafeAddressOf(kSecClass), unsafeAddressOf(kSecReturnRef), unsafeAddressOf(kSecAttrApplicationTag)]
		var values = [unsafeAddressOf(kSecClassIdentity), unsafeAddressOf(kCFBooleanTrue), unsafeAddressOf(privateTag)]
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		let attributes = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 3, &keyCallbacks, &valueCallbacks)
		
		var item: CFTypeRef?
		let status = SecItemCopyMatching(attributes, &item)
		guard status == noErr else {
			return nil
		}
		
		let identity = item as! SecIdentityRef
		return identity
	}
	
	/**
	Retrieves the Private key
	*/
	func retrievePrivateKey() -> SecKey? {
		
		return crypto.retrievePrivateKey()
	}
	
	/**
	Retrieves a RSA keys pair, creates one if it doesn't exist
	*/
	func retrieveAndStoreKeyDataPair() -> (publicKeyData: CFDataRef, privateKeyData: CFDataRef)? {
		
		guard let publicKey = try? crypto.retrieveAndStorePublicKeyData(), privateKey = try? crypto.retrieveAndStorePrivateKeyData() else {
			return nil
		}
		
		return (publicKey, privateKey)
	}
	
	/**
	Retrieves the main activation data: customer, patient and device identifiers
	*/
	func retrieveActivationIdentifiers() -> ActivationIdentifiers? {
		
		/*
		Retrieve customer identifier
		*/
		var customerId: Int!
		
		if let customerIdInternal = secretForKey(customerIdKey) {
			
			guard let customerIdExternal = Int(customerIdInternal) else {
				
				print("Activation data is invalid: customer identifier should be an integer value")
				return nil
			}
			
			customerId = customerIdExternal
		}
		
		/*
		Retrieve patient identifier
		*/
		guard let patientId = secretForKey(patientIdKey) else {
			return nil
		}
		
		/*
		Retrieve device identifier
		*/
		guard let deviceId = secretForKey(deviceIdKey) else {
			return nil
		}
		
		return (customerId, patientId, deviceId)
	}
	
	/**
	Retrieves the specified secret from keychain
	*/
	func secretForKey(key: String) -> String? {
		
		var error: NSError?
		let secret = SSKeychain.passwordForService(serviceKey, account: key, error: &error)
		
		if let error = error where secret == nil && error.code != Int(errSecItemNotFound) {
			
			print("Keychain secretForKey: \(error)")
		}
		
		return secret
	}

	/**
	Set/delete the specified secret from keychain
	*/
	func setSecret(secret: String?, forKey key: String) -> Void {
		
		var success = false
		var error: NSError?
		
		if let secret = secret {
		
			success = SSKeychain.setPassword(secret, forService: serviceKey, account: key, error: &error)
			
			guard success else {
				
				print("Keychain setSecret: \(error!)")
				return
			}
		}
		else {

			success = SSKeychain.deletePasswordForService(serviceKey, account: key, error: &error)
			
			if let error = error where !success && error.code != Int(errSecItemNotFound) {
				
				print("Keychain deleteSecret: \(error)")
			}
		}
	}
	
	/**
	Cleans up keychain
	*/
	func cleanup() -> Void {
		
		/*
		Cleanup signing identity, if there's any
		*/
//		let privateTag = crypto.privateTag
		var keys = [unsafeAddressOf(kSecClass), unsafeAddressOf(kSecReturnRef)]//, unsafeAddressOf(kSecAttrApplicationTag)]
		var values = [unsafeAddressOf(kSecClassIdentity), unsafeAddressOf(kCFBooleanTrue)]//, unsafeAddressOf(privateTag)]
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		let attributes = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 2, &keyCallbacks, &valueCallbacks)
		let status = SecItemDelete(attributes)
		
		guard status == noErr || status == errSecItemNotFound else {

			print("Keychain cleanup error \(status): unable to delete the certificate")
			return
		}
		
		/*
		Cleanup all other keychain data
		*/
		let accounts = SSKeychain.accountsForService(serviceKey) ?? []
		for account in accounts {
			
			/*
			Delete all the account data
			*/
			let key = account[kSSKeychainAccountKey] as! String
			setSecret(nil, forKey: key)
		}
	}

	/**
	The keys can be used from higher-level keychain managers
	*/
	let serviceKey = NSBundle.mainBundle().bundleIdentifier!

	let customerIdKey = "customerId"
	let patientIdKey = "patientId"
	let deviceIdKey = "deviceId"
	
	private let crypto = RSACrypto()
}
