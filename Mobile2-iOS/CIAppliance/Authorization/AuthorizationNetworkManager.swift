//
//  AuthorizationNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/17/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

typealias AuthorizationTokenRetrievalData = (nonce: String, customerId: Int, patientId: String, signature: String)

protocol AuthorizationNetworkManagerDelegate: class {
	
	/**
	Authorization is needed and the current token has become invalid. This func receives two completion handlers: the first is for the case we've already got a valid token and hence can reuse it. The second one is for the case when we don't have a token to reuse, and need to request one
	*/
	func networkManager(networkManager: AuthorizationNetworkManager, didReceiveAuthorizationRequestWithInvalidToken invalidToken: String?,
		existentTokenCompletion: ((existentToken: String)->Void),
		tokenRetrievalCompletion: ((retrievalData: AuthorizationTokenRetrievalData?)->Void))
	
	/**
	A new token has been successfully received from the token service
	*/
	func networkManager(networkManager: AuthorizationNetworkManager, didReceiveToken token: String)
}

class AuthorizationNetworkManager: NSObject {

	override init() {

		super.init()
		httpClient.authorizationRequestHandler = authorizationRequestHandler
	}
	
	weak var delegate: AuthorizationNetworkManagerDelegate?

	private var httpClient: HTTPClient {
		return HTTPClient.sharedHTTPClient
	}
}

//MARK:- Handling authorization requests from HTTP serive level

extension AuthorizationNetworkManager {
	
	private func authorizationRequestHandler(httpClient: HTTPClient, invalidToken: String?, completion: (token: String?)->Void) {
		
		/*
		This method can be called from multiple threads simultaneoously, because there can be many network calls that fail at the same time due to token invalidation. We need to manage cases like that:
		- cache the HTTP-service completion handler
		- if there's no pending token-retrieval operation start one
		- after the operation is completed all the completion handlers are invoked with the new token
		*/
		struct Static {
			static var completionHandlers: [(token: String?)->Void] = []
			static var locked: Bool = false
			static let backgroundOperationQueue = NSOperationQueue()
		}

		NSOperationQueue.mainQueue().addOperationWithBlock { () -> Void in

			/*
			All state-handling code is executed on the main queue. Ie, we manage the lock and completion handlers on the main thread only, to avoid race conditions between differen callers (ie, HTTP client's API calls that want a new token)
			*/
			Static.completionHandlers.append(completion)
			
			if !Static.locked {
				
				Static.locked = true

				Static.backgroundOperationQueue.addOperationWithBlock({
					
					() -> Void in

					self.handleAuthorizationRequestFromHTTPClient(httpClient, withInvalidToken: invalidToken) {
						
						(token: String?) in
						
						NSOperationQueue.mainQueue().addOperationWithBlock({
							
							() -> Void in
							
							for completionHandler in Static.completionHandlers {
								completionHandler(token: token)
							}
							Static.completionHandlers.removeAll(keepCapacity: true)
							
							Static.locked = false
						})
					}
				})
			}
		}
	}
	
	private func handleAuthorizationRequestFromHTTPClient(httpClient: HTTPClient, withInvalidToken invalidToken: String?, completion: (token: String?)->Void) {
		
		assert(NSOperationQueue.currentQueue() != NSOperationQueue.mainQueue(), "The authorization request handler mustn't be called on the main thread")
		
		delegate?.networkManager(self, didReceiveAuthorizationRequestWithInvalidToken: invalidToken,
			
			existentTokenCompletion: {
				
				/*
				We already have a valid token - try to use it
				*/
				(existentToken) -> Void in
				completion(token: existentToken)
			},
			
			tokenRetrievalCompletion: {
				
				/*
				We need to make an API call to retrieve a new authorization token
				*/
				(data) -> Void in
				
				guard let retrievalData = data else {
					
					/*
					It's impossible to get a token - authorization is impossible
					*/
					completion(token: nil)
					return
				}
				
				/*
				We've got data to generate the API call for a new token, so do it
				*/
				let parameters = [
					
					"NonceBase64": retrievalData.nonce,
					"CustomerId": retrievalData.customerId,
					"PatientId": retrievalData.patientId,
					"SignatureBase64": retrievalData.signature]
				
				httpClient.tokenPOST("api/CertificateTokens", parameters: parameters, start: nil,
					
					success: {
						
						/*
						The token service returned new token's data. Parse and apply it
						*/
						(task: NSURLSessionDataTask, result: AnyObject?) -> Void in
						
						guard let tokenPayload = result as? [String: AnyObject], let newToken = tokenPayload["Id"] as? String else {
							
							/*
							Token's data is invalid - authorization is impossible
							*/
							completion(token: nil)
							return
						}
						
						/*
						Apply the new token
						*/
						self.delegate?.networkManager(self, didReceiveToken: newToken)
						completion(token: newToken)
					},
					
					failure: {
						
						/*
						The token service returned an error - authorization is impossible
						*/
						(task: NSURLSessionDataTask?, error: NSError) -> Void in
						completion(token: nil)
				})
		})
	}
}
