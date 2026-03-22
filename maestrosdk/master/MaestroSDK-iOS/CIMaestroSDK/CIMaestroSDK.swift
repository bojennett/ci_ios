//
//  CIMaestroSDK.swift
//  CIMaestroSDK
//
//  Created by Joseph A Bennett on 10/28/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import Foundation
import CommonCrypto

public class CIMaestroSDK {
	private var mVersion		: String
	private var mIdentifier		: String
	private var mPatient		: CIMaestroPatient!
	private var mKeys			: ciKeyGeneration!
	private var mBaseURL		: String
	
	//--------------------------------------------------------------------------------
	//
	// Enumerated measurement types
	//
	//--------------------------------------------------------------------------------
	public enum measurementType: String {
		case Unknown				= "unknown"
		case BloodGlucose			= "bloodglucose"
		case BloodPressure			= "bloodpressure"
		case OxygenSaturation		= "oxygensaturation"
		case PeakFlow				= "peakflow"
		case Pedometer				= "pedometer"
		case Temperature			= "temperature"
		case Weight					= "weight"
	}
	 
	//--------------------------------------------------------------------------------
	//
	// Enumerated vital types
	//
	//--------------------------------------------------------------------------------
	public enum vitalType: String {
		case Unknown				= "unknown"
		case Diastolic				= "DiastolicBloodPressure"
		case FEV1_FVC				= "fev1_fvc"
		case ForcedExpiratoryVolume	= "forcedexpiratoryvolume"
		case ForcedVitalCapacity	= "forcedvitalcapacity"
		case Glucose				= "bloodglucose"
		case HeartRate				= "heartrate"
		case OxygenSaturation		= "oxygensaturation"
		case PeakExpiratoryFlow		= "peakexpiratoryflow"
		case RunningSteps			= "runningsteps"
		case Systolic				= "SystolicBloodPressure"
		case Temperature			= "temperature"
		case WalkingSteps			= "walkingsteps"
		case Weight					= "weight"
	}

	//--------------------------------------------------------------------------------
	//
	// Enumerated unit types
	//
	//--------------------------------------------------------------------------------
	public enum unit: String {
		case Unknown				= ""
		case BeatsPerMinute			= "BpM"
		case Celsius				= "C"
		case Fahrenheit				= "F"
		case Kilogram				= "kg"
		case Litre					= "L"
		case LitresPerMinute		= "L_min"
		case MilligramsPerDecilitre	= "mgdl"
		case MillimetresOfMercury	= "mmHg"
		case MillimolesPerLitre		= "mmol_L"
		case Percent				= "Percent"
		case Pound					= "Lbs"
		case StepsPerDay			= "steps_day"
	}
	
	//--------------------------------------------------------------------------------
	//
	// Callbacks
	//
	//--------------------------------------------------------------------------------
	public var v: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var d: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var i: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var w: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?
	public var e: ((_ value: String?, _ file: String, _ function: String, _ line: Int)->())?

	public var submitVitalSuccessful: (()->())?
	public var submitVitalFailed: ((_ error: String)->())?

	public var loginSuccessful: (()->())?
	public var loginFailed: ((_ error: [ String : Any ])->())?

	//--------------------------------------------------------------------------------
	//
	// Initialization
	//
	//--------------------------------------------------------------------------------
	public init(baseURL: String, version: String, identifier: String) {
		gblLog			= Log()
		mBaseURL		= baseURL
		mVersion		= version
		mIdentifier		= identifier
		
		gblLog?.v	= { value, file, function, line in self.v?(value, file, function, line) }
		gblLog?.d	= { value, file, function, line in self.d?(value, file, function, line) }
		gblLog?.i	= { value, file, function, line in self.i?(value, file, function, line) }
		gblLog?.w	= { value, file, function, line in self.w?(value, file, function, line) }
		gblLog?.e	= { value, file, function, line in self.e?(value, file, function, line) }
	}
	
	public func verbose(_ isTrue: Bool)	{ gblLog.verbose	= isTrue }
	public func info(_ isTrue: Bool)	{ gblLog.info		= isTrue }
	public func debug(_ isTrue: Bool)	{ gblLog.debug		= isTrue }
	public func warning(_ isTrue: Bool)	{ gblLog.warning	= isTrue }
	public func error(_ isTrue: Bool)	{ gblLog.error		= isTrue }

	//--------------------------------------------------------------------------------
	// Method Name: submitVital
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public func submitVital(type: CIMaestroSDK.measurementType, isFromDevice fromDevice: Bool, atEpoch epoch: Int, withVitals vitals: [ CIMaestroVital ]) {

		gblLog.v ("")

		// Get the date from the epoch
		let date				= Date(timeIntervalSince1970: TimeInterval(epoch))
		let format				= DateFormatter()
		format.timeZone			= .current
		format.dateFormat		= "yyyy-MM-dd'T'HH:mm:ssZ"
		let dateString			= format.string(from: date)
		
		// Build the dictionary
		var data				= [ String : Any ]()
		data["type"]			= type.rawValue
		
		var vitalDictionary		= [[ String : Any ]]()
		for thisVital in vitals {
			vitalDictionary.append(thisVital.dictionary)
		}
		data["Vitals"]			= vitalDictionary
		data["Device"]			= CIMaestroDevice(version: mVersion, identifier: mIdentifier).dictionary
		data["ClientId"]		= UUID().uuidString
		data["IsAutomated"]		= fromDevice
		data["ProcessingType"]	= "Production"
		data["ObservedUtc"]		= "\(dateString)"
		data["ObservedTz"]		= TimeZone.current.identifier
		
		// Create the JSON object and submit
		if let jwt = ciJWT.generate(keys: mKeys, patient: mPatient) {
			self._callVitalAPI(jwt: jwt, vital: data)
		}
		else {
			self.submitVitalFailed?("Couldn't generate JWT")
		}
	}
	
	//--------------------------------------------------------------------------------
	// Method Name: login
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	public func login(email: String, password: String) {
		gblLog.v ("email: \(email), password: \(password)")
		
		mKeys = ciKeyGeneration(email)
		
		if (mKeys.valid == true) {
			
			let device		= ciDeviceGeneration.getDevice()
			let telemetry	= ciDeviceGeneration.getTelemetry(mIdentifier)
			
			var dictionary	= [ String : Any ]()
			
			dictionary["username"]			= email
			dictionary["password"]			= password
			
			var fullDevice					= [ String : Any ]()
			for (key, value) in device { fullDevice[key] = value }
			fullDevice["telemetry"]			= telemetry
			
			var publicKey					= [ String : String ]()
			publicKey["fingerprintSha256"]	= mKeys.fingerprint
			publicKey["bytesBase64"]		= mKeys.base64Key

			fullDevice["publicKey"]			= publicKey
			
			dictionary["device"]			= fullDevice
			
			self._callLoginAPI(dictionary)
		}
		else {
			self.loginFailed?(["Error": "Cannot generate key"])
		}
	}

	//--------------------------------------------------------------------------------
	// Method Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private func _callLoginAPI(_ json: [ String : Any ]) {
		let headers = [
			"content-type": "application/json; charset=utf-8",
			"accept": "application/json,image/*,audio/*,video/*"
		]
		
		if let postData = (try? JSONSerialization.data(withJSONObject: json, options: [])) {
			var request = URLRequest(url: URL(string: "\(mBaseURL)/api/auth")!, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 20)
			
			request.httpMethod = "POST"
			request.allHTTPHeaderFields = headers
			request.httpBody = postData
			
			let task = URLSession.shared.dataTask(with: request as URLRequest) { data, response, error in
				guard let data = data,
					let response = response as? HTTPURLResponse,
					error == nil else { // check for fundamental networking error
						DispatchQueue.main.async { self.loginFailed?(["Error": error?.localizedDescription as Any] ) }
						return
				}
				
				var responseDictionary: [ String : Any ]!
				
				DispatchQueue.main.async {
					do {
						responseDictionary = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers) as? [ String : Any ]
					}
					catch {
						DispatchQueue.main.async { self.loginFailed?(["Error": "\(String(describing: String(data: data, encoding: .utf8)!))"]) }
						return
					}
					
					if responseDictionary != nil {
						if (response.statusCode == 200) {
							self.mPatient = CIMaestroPatient(responseDictionary)
							
							if let parsed = self.mPatient.json() {
								gblLog.v ("Patient: \(parsed)")
							}
							else {
								gblLog.e ("Cannot parse patient response object")
							}
							self.loginSuccessful?()
						}
						else {
							self.loginFailed?(responseDictionary)
						}
					}
					else {
						self.loginFailed?(["Error": "No response data returned"])
					}
				}
			}
			
			task.resume()
		}
	}
	
	//--------------------------------------------------------------------------------
	// Method Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	private func _callVitalAPI(jwt: String, vital: [ String : Any ]) {
		let headers = [
			"Authorization": "Bearer CI-HHM3-RJWT.\(jwt)",
			"content-type": "application/json; charset=utf-8",
			"accept": "application/json,image/*,audio/*,video/*"
		]
		
		let url	= "\(mPatient.vitalsServiceURL)/api/\(mPatient.customerNumber)/vitals/\(mPatient.patientID)"
		
		if let postData = (try? JSONSerialization.data(withJSONObject: vital, options: [])) {
			
			if let convertedString = String(data: postData, encoding: String.Encoding.utf8) {
				gblLog.v ("BODY (as string): \(convertedString)")
			}
			
			var request = URLRequest(url: URL(string: "\(url)")!, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 20)
			
			request.httpMethod = "POST"
			request.allHTTPHeaderFields = headers
			request.httpBody = postData
			
			let task = URLSession.shared.dataTask(with: request as URLRequest) { data, response, error in
				guard let data = data,
					let response = response as? HTTPURLResponse,
					error == nil else { // check for fundamental networking error
						DispatchQueue.main.async { self.submitVitalFailed?("\(["Error": error?.localizedDescription as Any])" ) }
						return
				}
				
				var responseDictionary: [ String : Any ]!
				
				DispatchQueue.main.async {
					do {
						responseDictionary = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers) as? [ String : Any ]
					}
					catch {
						DispatchQueue.main.async { self.submitVitalFailed?("\(["Error": "\(String(describing: String(data: data, encoding: .utf8)!))"])") }
						return
					}
					
					if responseDictionary != nil {						
						if (response.statusCode == 201) {
							self.submitVitalSuccessful?()
						}
						else {
							self.submitVitalFailed?("\(responseDictionary!)")
						}
					}
					else {
						self.submitVitalFailed?("\(["Error": "No response data returned"])")
					}
				}
			}
			
			task.resume()
		}
	}
	
}
