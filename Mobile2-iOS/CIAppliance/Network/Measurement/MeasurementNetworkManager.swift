//
//  MeasurementNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/23/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import Foundation

class MeasurementNetworkManager: NSObject {
	
	func submitMeasurements(measurements: [(Measurement, [MeasurementValue])],
		forCustomerWithId customerId: Int,
		patientWithId patientId: String,
		completion: (success: Bool, uploadedMeasurements: [(Measurement, String)], errors: [NSError]) -> Void) -> Void {
			
			/*
			Make a set of API calls, one for each measurement
			*/
			var handledMeasurements = [Measurement]()
			var uploadedMeasurements = [(Measurement, String)]()
			var errors = [NSError]()
			
			for (measurement, values) in measurements {
				
				let parameters = self.dynamicType.serializeMeasurement(measurement, withValues: values)

				httpClient.vitalsPOST("api/\(customerId)/Vitals/\(patientId)", parameters: parameters, start: nil, retry: nil,
					
					success: {
						
						(task: NSURLSessionDataTask, result: AnyObject?) -> Void in
						
						let newUID = (result as? [String: String])?["Id"] ?? measurement.UID
						uploadedMeasurements.append((measurement, newUID))
						
						handledMeasurements.append(measurement)
						if handledMeasurements.count == measurements.count {
							completion(success: true, uploadedMeasurements: uploadedMeasurements, errors: errors)
						}
					},
					
					failure: {
						
						(task: NSURLSessionDataTask?, error: NSError) -> Void in
						
						if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
							
							if let string = String(data: data, encoding: NSASCIIStringEncoding) {
								print(string)
							}
						}
						
						errors.append(error)
						
						handledMeasurements.append(measurement)
						if handledMeasurements.count == measurements.count {
							completion(success: (uploadedMeasurements.count > 0), uploadedMeasurements: uploadedMeasurements, errors: errors)
						}
				})
			}
	}
	
	/*
	TODO: This method is temporarily marked as non-private because of legacy reasons - some external classes use it
	*/
	class func serializeMeasurement(measurement: Measurement, withValues values: [MeasurementValue]) -> [String: AnyObject] {
		
		var vitals: [[String : AnyObject]] = []
		for value in values {
			
			let valueType = CIMeasurementValueType(rawValue: value.type.unsignedIntValue)
			let valueName = measurementValueAPINameForType(valueType)
            
            if value.value == Float(-9999.99){
                
                let vital = [
                    
                    "Name" : valueName,
                    "Value": value.value,
                    "Unit" : value.unit,
                    "IsNoReadingRecorded" : true
                ]
                vitals.append(vital)
            }
            else if value.value == Float(0)
            {
                continue
            }
            else{
                let vital = [
                    
                    "Name" : valueName,
                    "Value": value.value,
                    "Unit" : value.unit,
                    "IsNoReadingRecorded" : false
                ]
                
                vitals.append(vital)
            }
		}
		
		var parameters: [String : AnyObject] = [
			
			"Vitals" : vitals,
			
			/*"Notes" : [
			{
			"Title": "string",
			"Text": "string"
			}
			],*/
			"IsAutomated" : NSNumber(bool: !measurement.manual.boolValue)
		]
		
		parameters["ObservedUtc"] = HTTPClient.sharedHTTPClient.dateFormatter.stringFromDate(measurement.date)
		parameters["ObservedTz"] = measurement.timeZone.name
		
		if let processingType = measurement.processingType.toNetworkParameter() {
			
			parameters["ProcessingType"] = processingType
		}
		
		if let deviceRawData = measurement.deviceRawData {
			
			if let json = try? NSJSONSerialization.JSONObjectWithData(deviceRawData, options: []) {
				parameters["RawJson"] = json
			}
		}
		
		if let deviceInfo = measurement.deviceInfo {
			
			if let json = try? NSJSONSerialization.JSONObjectWithData(deviceInfo, options: []) {
				
				/*
				"Device" : {
				"UniqueIdentifier": "string",
				"BatteryPercent": 0,
				"BatteryMillivolts": 0,
				"Model": "string",
				"Version": "string"
				}
				*/
				parameters["Device"] = json
			}
		}
		
		return parameters
	}
	
	/*
	TODO: This method is temporarily marked as non-private because of legacy reasons - some CoreData's NSManagedObjects store this low-level API names directly, and we ought to handle those CoreData objects from outside of the receiver
	*/
	class func measurementValueAPINameForType(type: CIMeasurementValueType) -> String {
		
		var name: String!
		
		switch(type) {
			
		case CIMeasurementValueTypeOxygen:
			name = "OxygenSaturation"
		case CIMeasurementValueTypePulse:
			name = "HeartRate"
		case CIMeasurementValueTypeSystolic:
			name = "SystolicBloodPressure"
		case CIMeasurementValueTypeDiastolic:
			name = "DiastolicBloodPressure"
		case CIMeasurementValueTypeWeight:
			name = "Weight"
		case CIMeasurementValueTypeGlucose:
			name = "BloodGlucose"
		case CIMeasurementValueTypePeakExp:
			name = "PeakExpiratoryFlow"
		case CIMeasurementValueTypeForcedExp:
			name = "ForcedExpiratoryVolume"
		case CIMeasurementValueTypeTemperature:
			name = "Temperature"
		case CIMeasurementValueTypeForcedVitalCap:
			name = "ForcedVitalCapacity"
		case CIMeasurementValueTypeFEV1Ratio:
			name = "FEV1_FVC"
		case CIMeasurementValueTypeWalkingSteps:
			name = "WalkingSteps"
		case CIMeasurementValueTypeRunningSteps:
			name = "RunningSteps"
		default:
			assertionFailure("Unknown measurement value type: \(type)")
			name = "UNKNOWN"
		}
		
		return name
	}
	
	private var httpClient: HTTPClient {
		
		return HTTPClient.sharedHTTPClient
	}
}
