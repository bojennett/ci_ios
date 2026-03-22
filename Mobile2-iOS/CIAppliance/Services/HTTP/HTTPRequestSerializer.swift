//
//  HTTPRequestSerializer.swift
//
//
//  Created by Igor Vasilev on 7/30/15.
//  Copyright (c) 2015 Productive Edge LLC. All rights reserved.
//

import UIKit

/**
Serialization of Date, UUID, etc parameters, into the back-end acceptable format
*/
class HTTPRequestSerializer: AFJSONRequestSerializer {

	override func requestBySerializingRequest(request: NSURLRequest, withParameters parameters: AnyObject?, error: NSErrorPointer) -> NSURLRequest? {

		let request = super.requestBySerializingRequest(request, withParameters: prepareParameters(parameters), error: error)
		return request
	}

	private func prepareParameters(parameters: AnyObject!) -> AnyObject! {
		
		var result: AnyObject!
		
		if let p = parameters as? [String: AnyObject] {
			
			var serializedParameters = [String: AnyObject]()
			
			for (key, value) in p {
				
				if let uuid = value as? NSUUID {
					
					let serializedUUID = uuid.UUIDString
					serializedParameters[key] = serializedUUID
				}
				else if let date = value as? NSDate {
					
					let serializedDate = dateFormatter.stringFromDate(date)
					serializedParameters[key] = serializedDate
				}
				else {
					
					serializedParameters[key] = value
				}
			}
			
			result = serializedParameters
		}
		else {
			
			result = parameters
		}
		
		return result
	}
	
	/**
	This date formatter is widely used to serialize/deserialize any date parameters/data that are going through network
	*/
	let dateFormatter: NSDateFormatter = {
		
		var formatter = NSDateFormatter()
		let enUSPOSIXLocale = NSLocale(localeIdentifier: "en_US_POSIX")
		formatter.locale = enUSPOSIXLocale
		formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
		formatter.timeZone = NSTimeZone(forSecondsFromGMT: 0)
		return formatter
	}()
}

/**
Authorization
*/
extension HTTPRequestSerializer {

	convenience init(authorizationToken: String?) {
		
		self.init()
		applyAuthorizationToken(authorizationToken)
	}
	
	func retrieveAuthorizationToken() -> String? {
		
		let authorization = valueForHTTPHeaderField(self.dynamicType.authorizationHTTPHeaderField)
		let token = authorization?.stringByReplacingOccurrencesOfString("Bearer ", withString: "")
		return token
	}
	
	func applyAuthorizationToken(authorizationToken: String?) -> Void {

		if let authorizationToken = authorizationToken {
			setValue("Bearer " + authorizationToken, forHTTPHeaderField: self.dynamicType.authorizationHTTPHeaderField)
		}
		else {
			setValue(nil, forHTTPHeaderField: self.dynamicType.authorizationHTTPHeaderField)
		}
	}
	
	class func retrieveAuthorizationTokenFromRequest(request: NSURLRequest) -> String? {
		
		let authorization = request.valueForHTTPHeaderField(authorizationHTTPHeaderField)
		
		var token: String?
		if let authorization = authorization {
			token = authorization.stringByReplacingOccurrencesOfString("Bearer ", withString: "")
		}
		return token
	}
	
	private static let authorizationHTTPHeaderField = "Authorization"
}
