//
//  HTTPClient.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 12/22/15.
//  Copyright © 2015 Productive Edge, LLC. All rights reserved.
//

import UIKit

//MARK:- Basics

class HTTPClient: NSObject {

	/**
	Initialization
	*/
	static let sharedHTTPClient: HTTPClient = {
		
		let client = HTTPClient()
		return client
	}()
	
	/**
	Authorization handler closure. Is used when the receiver gets the 401 error during an API call and hence needs a new authorization token to proceed. The function's first parameter is the current token, which has leaded to the 401 error. The second parameter is a completion handler. When the function calculates the new token (or when it determines that it can not be calculated) it calls the completion handler with the new token as the parameter
	*/
	var authorizationRequestHandler: AuthorizationRequestHandler?
	typealias AuthorizationRequestHandler = (httpClient: HTTPClient, didReceiveAuthorizationRequestWithInvalidToken: String?, completion: (newToken: String?)->Void) -> Void
	
	/**
	Date formatting
	*/
	var dateFormatter: NSDateFormatter {
		return (commonService.requestSerializer as! HTTPRequestSerializer).dateFormatter
	}

	let dateOfBirthFormatter: NSDateFormatter = {
		
		var formatter = NSDateFormatter()
		let enUSPOSIXLocale = NSLocale(localeIdentifier: "en_US_POSIX")
		formatter.locale = enUSPOSIXLocale
		formatter.dateFormat = "yyyy-MM-dd"
		formatter.timeZone = NSTimeZone(forSecondsFromGMT: 0)
		return formatter
	}()

	/**
	Service managers and other private data
	*/
	private var deviceService: AFHTTPSessionManager?
	private var patientService: AFHTTPSessionManager?
	private var vitalsService: AFHTTPSessionManager?
	private var healthLibraryService: AFHTTPSessionManager?
	private var tokenService: AFHTTPSessionManager?
	
	private var commonService: AFHTTPSessionManager = {
		
		let service = AFHTTPSessionManager(baseURL: nil, sessionConfiguration: HTTPClient.sessionConfiguration)
		
		service.requestSerializer = HTTPRequestSerializer()//there is no authorization token yet at this point
		service.responseSerializer = AFJSONResponseSerializer()
		
		return service
	}()

	private static let sessionConfiguration: NSURLSessionConfiguration = {
		
		let sessionConfiguration = NSURLSessionConfiguration.defaultSessionConfiguration()
		sessionConfiguration.HTTPAdditionalHeaders = ["Accept" : "application/json"]
		return sessionConfiguration
	}()
	
	/*
	A serial queue to atomize the token operations
	*/
	private lazy var tokenAccessQueue: NSOperationQueue = {
		
		let queue = NSOperationQueue()
		queue.maxConcurrentOperationCount = 1
		return queue
	}()
}

//MARK:- Device service

extension HTTPClient {
	
	func applyServiceURLs(serviceURLs: HTTPServiceURLs?) {
		
		deviceServiceURL = serviceURLs?.device
		patientServiceURL = serviceURLs?.patient
		vitalsServiceURL = serviceURLs?.vitals
		healthLibraryServiceURL = serviceURLs?.healthLibrary
		tokenServiceURL = serviceURLs?.token
	}
	
	private(set) var deviceServiceURL: NSURL? {
		
		get {
			
			return deviceService?.baseURL
		}
		set(URL) {
			
			deviceService?.invalidateSessionCancelingTasks(true)
			
			if let URL = URL {
				
				deviceService = AFHTTPSessionManager(baseURL: URL, sessionConfiguration: HTTPClient.sessionConfiguration)
				
				guard let deviceService = deviceService else {
					return
				}

				deviceService.requestSerializer = HTTPRequestSerializer(authorizationToken: retrieveAuthorizationToken())
				deviceService.responseSerializer = AFJSONResponseSerializer()
				
				deviceService.reachabilityManager.startMonitoring()//TODO: this is the one service that is currently monitoring its reachability consider to change this
			}
			else {
				deviceService = nil
			}
		}
	}
	
	func deviceGET(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let deviceService = deviceService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "device service is unavailable"]))
            
			return
		}
		
		GET(deviceService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func devicePOST(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let deviceService = deviceService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "device service is unavailable"]))
			return
		}
		
		POST(deviceService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
    
    func devicePUT(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
        
        print(parameters)

		guard let deviceService = deviceService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "device service is unavailable"]))
			return
		}
		
		PUT(deviceService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
    }
}

//MARK:- Patient service

extension HTTPClient {
	
	private(set) var patientServiceURL: NSURL? {
		
		get {
			return patientService?.baseURL
		}
		set(URL) {
		
			patientService?.invalidateSessionCancelingTasks(true)
			
			if let URL = URL {

				patientService = AFHTTPSessionManager(baseURL: URL, sessionConfiguration: HTTPClient.sessionConfiguration)
				
				guard let patientService = patientService else {
					return
				}
				
				patientService.requestSerializer = HTTPRequestSerializer(authorizationToken: retrieveAuthorizationToken())
				patientService.responseSerializer = AFJSONResponseSerializer()
			}
			else {
				patientService = nil
			}
		}
	}
	
	func patientGET(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let patientService = patientService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "patient service is unavailable"]))
			return
		}
		
		GET(patientService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func patientPOST(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let patientService = patientService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "patient service is unavailable"]))
			return
		}
		
		POST(patientService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func patientPUT(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
        
        print("Health session start")
        print(parameters)
		
		guard let patientService = patientService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "patient service is unavailable"]))
			return
		}
		
		PUT(patientService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
}

//MARK:- Vitals service

extension HTTPClient {

	private(set) var vitalsServiceURL: NSURL? {
		
		get {
			return vitalsService?.baseURL
		}
		set(URL) {
		
			vitalsService?.invalidateSessionCancelingTasks(true)
			
			if let URL = URL {

				vitalsService = AFHTTPSessionManager(baseURL: URL, sessionConfiguration: HTTPClient.sessionConfiguration)
				
				guard let vitalsService = vitalsService else {
					return
				}

				vitalsService.requestSerializer = HTTPRequestSerializer(authorizationToken: retrieveAuthorizationToken())
				vitalsService.responseSerializer = AFJSONResponseSerializer()
			}
			else {
				vitalsService = nil
			}
		}
	}
	
	func vitalsGET(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let vitalsService = vitalsService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "vitals service is unavailable"]))
			return
		}
		
		GET(vitalsService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func vitalsPOST(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let vitalsService = vitalsService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "vitals service is unavailable"]))
			return
		}
		
		POST(vitalsService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}

	func vitalsMultipartPUT(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, constructingBodyHandler: ((AFMultipartFormData)->Void)?, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let vitalsService = vitalsService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "vitals service is unavailable"]))
			return
		}

		multipartPUT(vitalsService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, constructingBodyHandler: constructingBodyHandler, start: start, retry: retry, success: success, failure: failure)
	}
}

//MARK:- Health Library service

extension HTTPClient {
	
	private(set) var healthLibraryServiceURL: NSURL? {
		
		get {
			return healthLibraryService?.baseURL
		}
		set(URL) {
		
			healthLibraryService?.invalidateSessionCancelingTasks(true)
			
			if let URL = URL {

				healthLibraryService = AFHTTPSessionManager(baseURL: URL, sessionConfiguration: HTTPClient.sessionConfiguration)
				
				guard let healthLibraryService = healthLibraryService else {
					return
				}
				
				healthLibraryService.requestSerializer = HTTPRequestSerializer(authorizationToken: retrieveAuthorizationToken())
				healthLibraryService.responseSerializer = AFJSONResponseSerializer()
			}
			else {
				healthLibraryService = nil
			}
		}
	}
	
	func healthLibraryGET(URLString: String, parameters: AnyObject?, eTag: String?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let healthLibraryService = healthLibraryService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "health library service is unavailable"]))
			return
		}
		
		if let eTag = eTag {
			
			healthLibraryService.requestSerializer.cachePolicy = NSURLRequestCachePolicy.ReloadRevalidatingCacheData
			healthLibraryService.requestSerializer.setValue(eTag, forHTTPHeaderField:"If-None-Match")
		}
		
		GET(healthLibraryService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func healthLibraryPOST(URLString: String, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		guard let healthLibraryService = healthLibraryService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "health library service is unavailable"]))
			return
		}
		
		POST(healthLibraryService, URLString: URLString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
}

//MARK:- Token service

extension HTTPClient {
	
	private(set) var tokenServiceURL: NSURL? {
		
		get {
			
			return tokenService?.baseURL
		}
		set(URL) {
		
			tokenService?.invalidateSessionCancelingTasks(true)
			
			if let URL = URL {

				tokenService = AFHTTPSessionManager(baseURL: URL, sessionConfiguration: HTTPClient.sessionConfiguration)
				
				guard let tokenService = tokenService else {
					return
				}
				
				tokenService.requestSerializer = HTTPRequestSerializer()
				tokenService.responseSerializer = AFJSONResponseSerializer()
			}
			else {
				tokenService = nil
			}
		}
	}

	func tokenPOST(URLString: String, parameters: AnyObject?, start: StartSessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
		
		guard let tokenService = tokenService else {
			
			failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason": "token service is unavailable"]))
			return
		}

		POST(tokenService, URLString: URLString, parameters: parameters, handleAuthorization: false, start: start, retry: nil, success: success, failure: failure)
	}
}

//MARK:- Common service

extension HTTPClient {
	
	func GET(URL: NSURL, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		GET(commonService, URLString: URL.absoluteString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func POST(URL: NSURL, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		POST(commonService, URLString: URL.absoluteString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
	
	func PUT(URL: NSURL, parameters: AnyObject?, handleAuthorization: Bool = true, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		PUT(commonService, URLString: URL.absoluteString, parameters: parameters, handleAuthorization: handleAuthorization, start: start, retry: retry, success: success, failure: failure)
	}
}

//MARK:- Other service functionality

extension HTTPClient {
	
	typealias StartSessionTaskHandler = (task: NSURLSessionDataTask) -> Void
	typealias RetrySessionTaskHandler = (newTask: NSURLSessionDataTask) -> Void
	typealias SuccessResponseHandler = (task: NSURLSessionDataTask, result: AnyObject?) -> Void
	typealias FailureResponseHandler = (task: NSURLSessionDataTask?, error: NSError) -> Void
	
	private func GET(service: AFHTTPSessionManager, URLString: String, parameters: AnyObject?, handleAuthorization: Bool, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
		
		/*
		First, prepare the call
		*/
		initiateSessionTaskWithAuthorization(handleAuthorization, failure: failure) {
			
			/*
			The session task is successfully initiated. Do the actual API call
			*/
			let task = service.GET(URLString, parameters: parameters, progress: nil, success: success,
			                       
			                       failure: {
									
									(task: NSURLSessionDataTask?, error: NSError) in
									
									/*
									Try to handle the failure automatically
									*/
									self.handleFailureForSessionTask(task, error: error, handleAuthorizationFailure: handleAuthorization, retry: retry, failure: failure,
										
										newTaskRetrieval: {
											
											/*
											This closure creates a copy of the original API call, but with the external failure handler (to avoid potential loops). It is used if we need to retry the original API call
											*/
											return service.GET(URLString, parameters: parameters, progress: nil, success: success, failure: failure)
									})
			})
			
			/*
			The task is successfully started
			*/
			if let task = task {
				start?(task: task)
			}
		}
	}
	
	private func POST(service: AFHTTPSessionManager, URLString: String, parameters: AnyObject?, handleAuthorization: Bool, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
		
		/*
		First, prepare the call
		*/
        
        print("*^*^*")
        print(parameters)

		initiateSessionTaskWithAuthorization(handleAuthorization, failure: failure) {
			
			/*
			The session task is successfully initiated. Do the actual API call
			*/
			let task = service.POST(URLString, parameters: parameters, progress: nil, success: success,
			                        
			                        failure: {
										
										(task: NSURLSessionDataTask?, error: NSError) in
										
										/*
										Try to handle the failure automatically
										*/
										self.handleFailureForSessionTask(task, error: error, handleAuthorizationFailure: handleAuthorization, retry: retry, failure: failure,
											
											newTaskRetrieval: {
												
												/*
												This closure creates a copy of the original API call, but with the external failure handler (to avoid potential loops). It is used if we need to retry the original API call
												*/
												return service.POST(URLString, parameters: parameters, progress: nil, success: success, failure: failure)
										})
			})
			
			/*
			The task is successfully started
			*/
			if let task = task {
				start?(task: task)
			}
		}
	}
	
	private func PUT(service: AFHTTPSessionManager, URLString: String, parameters: AnyObject?, handleAuthorization: Bool, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {

		/*
		First, prepare the call
		*/
        
        print("*^*^*")
        print(parameters)
		initiateSessionTaskWithAuthorization(handleAuthorization, failure: failure) {
			
			/*
			The session task is successfully initiated. Do the actual API call
			*/
			let task = service.PUT(URLString, parameters: parameters, success: success,
			                       
			                       failure: {
									
									(task: NSURLSessionDataTask?, error: NSError) in
									
									/*
									Try to handle the failure automatically
									*/
									self.handleFailureForSessionTask(task, error: error, handleAuthorizationFailure: handleAuthorization, retry: retry, failure: failure,
										
										newTaskRetrieval: {
											
											/*
											This closure creates a copy of the original API call, but with the external failure handler (to avoid potential loops). It is used if we need to retry the original API call
											*/
											return service.PUT(URLString, parameters: parameters, success: success, failure: failure)
									})
			})
			
			/*
			The task is successfully started
			*/
			if let task = task {
				start?(task: task)
			}
		}
	}
	
	private func multipartPUT(service: AFHTTPSessionManager, URLString: String, parameters: AnyObject?, handleAuthorization: Bool, constructingBodyHandler: ((AFMultipartFormData)->Void)?, start: StartSessionTaskHandler?, retry: RetrySessionTaskHandler?, success: SuccessResponseHandler?, failure: FailureResponseHandler?) {
		
		/*
		First, prepare the call
		*/
		initiateSessionTaskWithAuthorization(handleAuthorization, failure: failure) {
			
			/*
			The session task is successfully initiated. Do the actual API call
			*/
			let task = service.PUT(URLString, parameters: parameters, constructingBodyWithBlock: constructingBodyHandler, success: success,
			                       
			                       failure: {
									
									(task: NSURLSessionDataTask?, error: NSError) in
									
									/*
									Try to handle the failure automatically
									*/
									self.handleFailureForSessionTask(task, error: error, handleAuthorizationFailure: handleAuthorization, retry: retry, failure: failure,
										
										newTaskRetrieval: {
											
											/*
											This closure creates a copy of the original API call, but with the external failure handler (to avoid potential loops). It is used if we need to retry the original API call
											*/
											return service.PUT(URLString, parameters: parameters, constructingBodyWithBlock: constructingBodyHandler, success: success, failure: failure)
									})
			})
			
			/*
			The task is successfully started
			*/
			if let task = task {
				start?(task: task)
			}
		}
	}
	
	/**
	An API call preparation
	*/
	private func initiateSessionTaskWithAuthorization(handleAuthorization: Bool, failure: FailureResponseHandler?, success: ()->Void) {
		
		/*
		Currently we only check for the token existence here. Consider to add an expiration check
		*/
		if handleAuthorization {

			if let _ = retrieveAuthorizationToken() {
				success()
			}
			else {
				
				/*
				We don't have any token to authorize the call, so try to obtain one
				*/
				guard let authorizationRequestHandler = self.authorizationRequestHandler else {
					
					failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "unable to retrieve authorization token"]))//TODO: basically, this should be a general authorization error (HTTP 401)
					return
				}
				
				authorizationRequestHandler(httpClient: self, didReceiveAuthorizationRequestWithInvalidToken: nil) {
					
					(newToken: String?) in
					
					guard let newToken = newToken else {
						
						failure?(task: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "unable to retrieve authorization token"]))//TODO: basically, this should be a general authorization error (HTTP 401)
						return
					}
					
					/*
					We've got a new authorization token, apply it
					*/
					self.applyAuthorizationToken(newToken)
					success()
				}
			}
		}
		else {
			success()
		}
	}
	
	/**
	Internal failure handler for service calls
	*/
	private func handleFailureForSessionTask(task: NSURLSessionDataTask?, error: NSError, handleAuthorizationFailure: Bool, retry: RetrySessionTaskHandler?, failure: FailureResponseHandler?, newTaskRetrieval: ()->NSURLSessionDataTask?) {
		
		/*
		Try to handle the failure automatically
		*/
		startFailureHandlingForSessionTask(task, handleAuthorizationFailure: handleAuthorizationFailure) {
			
			(handled: Bool) in
			
			/*
			Finalize the failure handling
			*/
			self.finalizeFailureHandlingForSessionTask(task, andError: error, handledSuccessfully: handled, retry: retry, failure: failure, newTaskRetrieval: newTaskRetrieval)
		}
	}

	private func startFailureHandlingForSessionTask(task: NSURLSessionDataTask?, handleAuthorizationFailure: Bool, completion: (failureHandled: Bool)->Void) {
		
		/*
		Currently we can automatically handle authorization failures only
		*/
		guard let response = task?.response as? NSHTTPURLResponse where (response.statusCode == 401 && handleAuthorizationFailure) else {
			
//			#if DEBUG
//			if let response = task?.response as? NSHTTPURLResponse {
//				print(response.statusCode)
//			}
//			#endif
			
			completion(failureHandled: false)
			return
		}
		
		/*
		We've got an authorization failure, try to obtain a new authorization token
		*/
		guard let authorizationRequestHandler = self.authorizationRequestHandler else {
			
			completion(failureHandled: false)
			return
		}
		
		/*
		Retrieve authorization token that has been used for this particular API call. Note that it can be different from what's currently set in the receiver, because it could be changed during the call
		*/
		var currentToken: String?
		if let request = task?.currentRequest {
			currentToken = HTTPRequestSerializer.retrieveAuthorizationTokenFromRequest(request)
		}
		
		/*
		Ask the authorization handler for a new token, providing it with an invalid one
		*/
		authorizationRequestHandler(httpClient: self, didReceiveAuthorizationRequestWithInvalidToken: currentToken) {
			
			(newToken: String?) in
			
			guard let newToken = newToken else {
				
				completion(failureHandled: false)
				return
			}
			
			/*
			We've got a new authorization token, apply it
			*/
			self.applyAuthorizationToken(newToken)
			completion(failureHandled: true)
		}
	}
	
	private func finalizeFailureHandlingForSessionTask(originalTask: NSURLSessionDataTask?, andError error: NSError, handledSuccessfully handled: Bool, retry: RetrySessionTaskHandler?, failure: FailureResponseHandler?, newTaskRetrieval: ()->NSURLSessionDataTask?) {
		
		var newTask: NSURLSessionDataTask?
		
		if handled {
			
			/*
			The failure is handled automatically - try to repeat the API call
			*/
			newTask = newTaskRetrieval()
		}
		
		if let newTask = newTask {
			
			/*
			The API call is repeated
			*/
			retry?(newTask: newTask)
		}
		else {
			
			/*
			Failure can not be handled automatically - call the external failure handler
			*/
			failure?(task: originalTask, error: error)
		}
	}
}

//MARK:- Cancelling Tasks and Cleaning up

extension HTTPClient {
	
	func cancelAllTasksAndWait() {

		cancelAllTasks()
		waitAllCompletionHandlers()
	}
	
	func cleanup() {
		
		applyServiceURLs(nil)
		applyAuthorizationToken(nil)
	}
	
	private func cancelAllTasks() {
		
		/*
		Cancel all API calls
		*/
		var allTasks: [NSURLSessionTask] = commonService.tasks
		
		/*
		Device service
		*/
		if let deviceTasks = deviceService?.tasks {
			
			allTasks += deviceTasks
		}
		
		/*
		Patient service
		*/
		if let patientTasks = patientService?.tasks {
			
			allTasks += patientTasks
		}
		
		/*
		Vitals service
		*/
		if let vitalsTasks = vitalsService?.tasks {
			
			allTasks += vitalsTasks
		}
		
		/*
		Health Library service
		*/
		if let healthLibraryTasks = healthLibraryService?.tasks {
			
			allTasks += healthLibraryTasks
		}
		
		/*
		Token service
		*/
		if let tokenTasks = tokenService?.tasks {
			
			allTasks += tokenTasks
		}
		
		/*
		Cancel all the tasks
		*/
		for task in allTasks {
			task.cancel()
		}
	}
	
	private func waitAllCompletionHandlers() {
		
		/*
		Wait for completion of all the tasks
		*/
		let services = [
			
			self.commonService,
			self.deviceService,
			self.patientService,
			self.vitalsService,
			self.healthLibraryService,
			self.tokenService
		]
		
//		dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
//			
//			for service in services {
//				service?.operationQueue.cancelAllOperations()
//			}
//		}
		
		for service in services {
			service?.operationQueue.waitUntilAllOperationsAreFinished()
		}
	}
}

//MARK:- Authorization token atomization

private extension HTTPClient {
	
	/*
	Authorization token to authorize API calls (all but the token service's ones, which don't require authorization)
	*/
	func retrieveAuthorizationToken() -> String? {
		
		var result: String?

		let operation = NSBlockOperation { 
			result = (self.commonService.requestSerializer as! HTTPRequestSerializer).retrieveAuthorizationToken()
		}
		tokenAccessQueue.addOperations([operation], waitUntilFinished: true)
		
		return result
	}
	
	func applyAuthorizationToken(newToken: String?) {
		
		let operation = NSBlockOperation {

			(self.commonService.requestSerializer as? HTTPRequestSerializer)?.applyAuthorizationToken(newToken)
			(self.deviceService?.requestSerializer as? HTTPRequestSerializer)?.applyAuthorizationToken(newToken)
			(self.patientService?.requestSerializer as? HTTPRequestSerializer)?.applyAuthorizationToken(newToken)
			(self.vitalsService?.requestSerializer as? HTTPRequestSerializer)?.applyAuthorizationToken(newToken)
			(self.healthLibraryService?.requestSerializer as? HTTPRequestSerializer)?.applyAuthorizationToken(newToken)
		}
		tokenAccessQueue.addOperations([operation], waitUntilFinished: false)
	}
}

struct HTTPServiceURLs {
	
	var device: NSURL?
	var patient: NSURL?
	var vitals: NSURL?
	var healthLibrary: NSURL?
	var token: NSURL?
	
	var full: Bool {
		
		guard let _ = device, let _ = patient, let _ = vitals, let _ = healthLibrary, let _ = token else {
			return false
		}
		
		return true
	}
}
