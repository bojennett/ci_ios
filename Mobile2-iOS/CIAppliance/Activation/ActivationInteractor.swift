//
//  ActivationInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/4/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class ActivationInteractor: NSObject {

	override init() {
		
		super.init()

		/*
		Retrieve root URL previously stored in keychain, if it exists, and apply it to network manager
		*/
		let deviceURL = keychainManager.deviceServiceURL
		let patientURL = keychainManager.patientServiceURL
		let vitalsURL = keychainManager.vitalsServiceURL
		let healthLibraryURL = keychainManager.healthLibraryServiceURL
		let tokenURL = keychainManager.tokenServiceURL
		let serviceURLs = HTTPServiceURLs(device: deviceURL, patient: patientURL, vitals: vitalsURL, healthLibrary: healthLibraryURL, token: tokenURL)

		networkManager.applyServiceURLs(serviceURLs)
	}
	
	/**
	Check for signing identity and identifiers existence: it means that the device is activated
	*/
	var activated: Bool {

		var result: Bool!
		
		if let _ = keychainManager.retrieveIdentity(), let _ = keychainManager.retrieveActivationIdentifiers() {
			
			result = true
		}
		else {
			result = false
		}
		
		return result
	}
	
	/**
	Retrieve root URL and deployment number using the activation code
	*/
	func applyActivationCode(activationCode: String, withCompletion completion: () -> Void) -> Void {

		/*
		Reset the applied activation code
		*/
		applyActivationCode(nil)
		
		/*
		Pre-validate code
		*/
		guard validateActivationCode(activationCode) else {
			
			completion()
			return
		}
		
		/*
		Retrieve root URL with the activation code
		*/
		guard let (rootURL, deploymentNumber) = resolveActivationCode(activationCode) else {

			completion()
			return
		}
		
		networkManager.applyRootURL(rootURL, withCompletion: {
			
			(serviceURLs: HTTPServiceURLs) in
			
			let applied = serviceURLs.full
			
			if applied {

				/*
				Activation code is successfully applied
				*/
				self.applyActivationCode(activationCode)
				
				self.networkManager.activationCode = activationCode

				self.keychainManager.deviceServiceURL = serviceURLs.device
				self.keychainManager.patientServiceURL = serviceURLs.patient
				self.keychainManager.vitalsServiceURL = serviceURLs.vitals
				self.keychainManager.healthLibraryServiceURL = serviceURLs.healthLibrary
				self.keychainManager.tokenServiceURL = serviceURLs.token
        
				CISettings.setCustomerNumber("\(deploymentNumber)")//consider to move this into keychain manager/service layer (legacy: Save the customer number string for other functions that use it)
			}
			
			completion()
		})
	}
	
	func appliedActivationCode() -> String? {

		var code: String?
		
		dispatch_sync(activationLockQueue) {
			code = self.activationCode
		}
		
		return code
	}
	
	private func applyActivationCode(activationCode: String?) {

		dispatch_sync(self.activationLockQueue) {
			self.activationCode = activationCode
		}
	}
	
	private var activationCode: String?
	private lazy var activationLockQueue = dispatch_queue_create("com.HHActivationInteractor.LockQueue", DISPATCH_QUEUE_SERIAL)
	
	private func validateActivationCode(activationCode: String) -> Bool {
		
		let regex = "[0-9A-Z]{7,10}"
		let valid = NSPredicate(format: "SELF MATCHES %@", regex).evaluateWithObject(activationCode)
		return valid
	}
	
	/**
	1. Retrieve RSA keys
	2. Generate CSR
	3. Perform activation
	*/
	func activateWithDateOfBirth(dateOfBirth: NSDate, completion: (success: Bool, error: NSError?) -> Void) -> Void {

		/*
		Retrieve system and device info
		*/
		let device = UIDevice.currentDevice()
		let processInfo = NSProcessInfo.processInfo()
		let deviceInfo = "\(device.model), \(device.systemName) \(processInfo.operatingSystemVersionString)"
		
		let deviceId = device.identifierForVendor
		
		/*
		Retrieve key pair
		*/
		guard let (publicKeyData, privateKeyData) = keychainManager.retrieveAndStoreKeyDataPair() else {
			
			completion(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Can not retrieve RSA"]))//change this later
			return
		}
		
		/*
		Create CSR
		*/
		let CSR = CIOpenSSL.CSRPEMWithKeyPublicKeyData(publicKeyData, privateKeyData: privateKeyData)
		
		/*
		Perform activation
		*/
		networkManager.activateWithDateOfBirth(dateOfBirth,
			CSR: CSR,
			systemVersion: "iOS",
			deviceInfo: deviceInfo,
			deviceId: deviceId,
			
			success:
			{
				(certificatePEM: String, customerId: Int, patientId: String, deviceId: NSUUID?) -> Void in

				/*
				Convert certificate from PEM into DER format
				*/
				guard let certificateDER = CIOpenSSL.certificateDERFromPEM(certificatePEM) else {
					
					completion(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "invalid PEM certificate"]))//change this later
					return
				}
				
				/*
				Convert DER certificate and private key into iOS Security framework 'identity', store it into keychain and setup network manager for further authentication
				*/
				let signIdentity = self.keychainManager.createAndStoreIdentityWithCertificateDER(certificateDER)
			
				guard let _ = signIdentity else {

					completion(success: false, error: NSError(domain: "", code: 0, userInfo: ["reason" : "invalid DER certificate"]))//change this later
					return
				}

				/*
				Store all other activation data in keychain
				*/
				self.keychainManager.applyCustomerId(customerId, patientId: patientId, deviceId: deviceId)

				/*
				Reset the activation code
				*/
				self.applyActivationCode(nil)
				
				completion(success: true, error: nil)
			},
			
			failure: {
				
				(error) -> Void in
				
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print(string)
					}
				}
				
				completion(success: false, error: error)
		})
	}
	
	private func resolveActivationCode(activationCode: String) -> (NSURL, Int)? {
		
		/*
		Retrieve deploy number from the activation code, and produce root URL using it
		*/
		guard let decoded = UInt64(activationCode.decodeBase32String()) else {
			return nil
		}
		
		let shifted = (decoded >> 32)
		let deploy = (UInt16)(shifted & 0xFFFF)
		
		let host = "dep\(deploy).config.cihealthharmony.net"
		let url = NSURL(scheme: "https", host: host, path: "/")!
		return (url, Int(deploy))
	}

	private let networkManager = ActivationNetworkManager()
	private let keychainManager = ActivationKeychainManager()
}
