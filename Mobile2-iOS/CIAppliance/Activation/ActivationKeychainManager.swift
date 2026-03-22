//
//  ActivationKeychainManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/5/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//


class ActivationKeychainManager: NSObject {

	/**
	Retrieves Signing Identity previously stored into keychain, if it exists
	*/
	func retrieveIdentity() -> SecIdentityRef? {

		return keychain.retrieveIdentity()
	}
	
	func retrieveActivationIdentifiers() -> ActivationIdentifiers? {
		
		return keychain.retrieveActivationIdentifiers()
	}
	
	/**
	Converts DER certificate and private key (that should be already stored in keychain by this moment) into iOS Security Framework signing identity. Stores the identity, then returns it
	*/
	func createAndStoreIdentityWithCertificateDER(certificateDER: CFDataRef) -> SecIdentityRef? {
		
		guard let cert = SecCertificateCreateWithData(nil, certificateDER) else {
			return nil
		}
		
		/*
		Install certificate into keychain
		*/
		var keys = [unsafeAddressOf(kSecValueRef), unsafeAddressOf(kSecClass)]
		var values = [unsafeAddressOf(cert), unsafeAddressOf(kSecClassCertificate)]
		var keyCallbacks = kCFTypeDictionaryKeyCallBacks
		var valueCallbacks = kCFTypeDictionaryValueCallBacks
		let attributes = CFDictionaryCreate(kCFAllocatorDefault, &keys, &values, 2, &keyCallbacks, &valueCallbacks)

		let status = SecItemAdd(attributes, nil)
		guard status == noErr else {
			return nil
		}
		
		/*
		Retrieve the newly created Signing identity from Keychain
		*/
		guard let identity = retrieveIdentity() else {
			return nil
		}
		
		return identity
	}
	
	var deviceServiceURL: NSURL? {
		
		get {
			return serviceURLForKey("deviceServiceURL")
		}
		
		set(newURL) {
			setServiceURL(newURL, forKey: "deviceServiceURL")
		}
	}
	
	var patientServiceURL: NSURL? {
		
		get {
			return serviceURLForKey("patientServiceURL")
		}
		
		set(newURL) {
			setServiceURL(newURL, forKey: "patientServiceURL")
		}
	}
	
	var vitalsServiceURL: NSURL? {
		
		get {
			return serviceURLForKey("vitalsServiceURL")
		}
		
		set(newURL) {
			setServiceURL(newURL, forKey: "vitalsServiceURL")
		}
	}
	
	var healthLibraryServiceURL: NSURL? {
		
		get {
			return serviceURLForKey("healthLibraryServiceURL")
		}
		
		set(newURL) {
			setServiceURL(newURL, forKey: "healthLibraryServiceURL")
		}
	}
	
	var tokenServiceURL: NSURL? {
		
		get {
			return serviceURLForKey("tokenServiceURL")
		}
		
		set(newURL) {
			setServiceURL(newURL, forKey: "tokenServiceURL")
		}
	}
    
	private func serviceURLForKey(key: String) -> NSURL? {

		guard let path = keychain.secretForKey(key) else {
			return nil
		}

		let url = NSURL(string: path)
		return url
	}
	
	private func setServiceURL(url: NSURL?, forKey key: String) -> Void {

		let path = url?.absoluteString
		keychain.setSecret(path, forKey: key)
	}
	
	func applyCustomerId(customerId: Int, patientId: String, deviceId: NSUUID?) {
		
		var success = false
		var error: NSError?
		
		/*
		Apply new customer identifier
		*/
		success = SSKeychain.setPassword("\(customerId)", forService: keychain.serviceKey, account: keychain.customerIdKey, error: &error)
		
		guard success else {
			
			print("ActivationKeychainManager, applying customer id: \(error)")
			return
		}
		
		/*
		Apply new patient identifier
		*/
		success = SSKeychain.setPassword(patientId, forService: keychain.serviceKey, account: keychain.patientIdKey, error: &error)
		
		guard success else {
			
			print("ActivationKeychainManager, applying patient id: \(error)")
			return
		}
		
		/*
		Apply new device identifier
		*/
		if let deviceId = deviceId {
			
			success = SSKeychain.setPassword(deviceId.UUIDString, forService: keychain.serviceKey, account: keychain.deviceIdKey, error: &error)
			
			guard success else {
				
				print("Applying device id: \(error)")
				return
			}
		}
	}
	
	/**
	Retrieves a RSA keys pair, creates one if it doesn't exist
	*/
	func retrieveAndStoreKeyDataPair() -> (publicKeyData: CFDataRef, privateKeyData: CFDataRef)? {

		return keychain.retrieveAndStoreKeyDataPair()
	}

	private let keychain = Keychain()
}
