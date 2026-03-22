//
//  AuthorizationInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/17/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class AuthorizationInteractor: NSObject {
	
	override init() {
		
		super.init()
		networkManager.delegate = self
	}
	
	private let networkManager = AuthorizationNetworkManager()
	private let keychainManager = AuthorizationKeychainManager()
}

extension AuthorizationInteractor: AuthorizationNetworkManagerDelegate {
	
	/**
	Authorization is needed and the current token has become invalid. This func receives two completion handlers: the first is for the case we've already got a valid token stored into the keychain and hence can reuse it. The second one is for the case when we don't have a token to reuse, and need to request one
	*/
	func networkManager(networkManager: AuthorizationNetworkManager, didReceiveAuthorizationRequestWithInvalidToken invalidToken: String?,
		existentTokenCompletion: (existentToken: String)->Void,
		tokenRetrievalCompletion: (retrievalData: AuthorizationTokenRetrievalData?)->Void) {

		/*
		Try to use current token, if it's valid
		*/
		var tryCurrentToken: Bool!
		let currentToken = keychainManager.retrieveToken()
		
		if let currentToken = currentToken {

			/*
			There is some current token, check if it's not the same as the invalid one
			*/
			if let invalidToken = invalidToken {
				
				tryCurrentToken = currentToken != invalidToken
			}
			else {
				
				tryCurrentToken = true
			}
		}
		else {
			
			/*
			There is no current token, so we can't use it
			*/
			tryCurrentToken = false
		}
		
		if tryCurrentToken! {
			
			/*
			Try to use the token we've already got in keychain
			*/
			existentTokenCompletion(existentToken: currentToken!)
		}
		else {
		
			/*
			The current token either doesn't exist or is not valid, request a new one.
			First, generate a nonce
			*/
			let nonce = generateNonce()
			
			/*
			Retrieve customer and patiend identifiers
			*/
			guard let (customerId, patientId, _) = keychainManager.retrieveActivationIdentifiers() else {
				
				tokenRetrievalCompletion(retrievalData: nil)
				return
			}
			
			/*
			Create a signature
			*/
			let messageToSign = nonce + "\n" + "\(customerId)" + "\n" + patientId.lowercaseString
			
			guard let signature = keychainManager.signMessage(messageToSign) else {
				
				tokenRetrievalCompletion(retrievalData: nil)
				return
			}
			
			/*
			Return the generated token-retrieval data
			*/
			tokenRetrievalCompletion(retrievalData: (nonce, customerId, patientId, signature))
		}
	}
	
	/**
	A new token has been successfully received from the token service
	*/
	func networkManager(networkManager: AuthorizationNetworkManager, didReceiveToken token: String) {
		
		keychainManager.storeToken(token)
	}
	
	private func generateNonce() -> String {

		var bytes = [UInt8](count: 16, repeatedValue: 0)
		
		/*
		First 16 bytes
		*/
		NSUUID().getUUIDBytes(&bytes)
		let data = NSMutableData(bytes: &bytes, length: 16)

		/*
		Last 16 bytes
		*/
		NSUUID().getUUIDBytes(&bytes)
		data.appendBytes(bytes, length: 16)

		/*
		Calculate a base64 string from the 32-bytes data
		*/
		let base64Nonce = data.base64EncodedStringWithOptions([])
		return base64Nonce
	}
}
