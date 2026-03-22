//
//  PatientConfiguration.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

@objc (PatientConfiguration)

class PatientConfiguration: NSObject {
    
    //TODO: Michael Kral: I am assuming if a bool is not found, the value should be false. Remove this TODO if correct.
    struct DeviceSettings {
        
        var isWeightAutomated :Bool = false
        var isWeightManual :Bool = false
        var isBloodPressureAutomated :Bool = false
        var isBloodPressureManual :Bool = false
        var isPulseOxAutomated :Bool = false
        var isPulseOxManual :Bool = false
		
		var isBloodGlucoseAutomated :Bool = false
		var bloodGlucoseApplication: String?
        var isBloodGlucoseManual :Bool = false
		
        var isPeakFlowAutomated :Bool = false
        var isPeakFlowManual :Bool = false
        var isTemperatureAutomated :Bool = false
        var isTemperatureManual :Bool = false
        var isPedometerAutomated :Bool = false
        var isPedometerManual :Bool = false
        var isPinCodeRequired :Bool = false
		var iHealthAccount: String?
		var messagingHubURL: NSURL?
        var pinCode :String?
		
		func print() -> String {
			
			return "isWeightAutomated: \(isWeightAutomated)" + "\n" + "isWeightManual: \(isWeightManual)" + "\n" + "isBloodPressureAutomated: \(isBloodPressureAutomated)" + "\n" + "isBloodPressureManual: \(isBloodPressureManual)" + "\n" + "isPulseOxAutomated: \(isPulseOxAutomated)" + "\n" + "isPulseOxManual: \(isPulseOxManual)" + "\n" + "isBloodGlucoseAutomated: \(isBloodGlucoseAutomated)" + "blood glucose external app scheme: \(bloodGlucoseApplication)" + "\n" + "isBloodGlucoseManual: \(isBloodGlucoseManual)" + "\n" + "isPeakFlowAutomated: \(isPeakFlowAutomated)" + "\n" + "isPeakFlowManual: \(isPeakFlowManual)" + "\n" + "isTemperatureAutomated: \(isTemperatureAutomated)" + "\n" + "isTemperatureManual: \(isTemperatureManual)" + "\n" + "isPedometerAutomated: \(isPedometerAutomated)" + "\n" + "isPedometerManual: \(isPedometerManual)" + "\n" + "isPinCodeRequired: \(isPinCodeRequired)" + "\n" + "iHealthAccount: \(iHealthAccount)" + "\n" + "messagingHubURL: \(messagingHubURL)" + "\n" + "pinCode: \(pinCode)" + "\n"
		}
   
    }
    
    private var httpClient: HTTPClient {
        
        return HTTPClient.sharedHTTPClient
    }
    
    private func vitalOptionsTypeForSettings(automatedSetting automatedSetting: Bool, manualSetting :Bool) -> CIVitalOptionsType
    {
        
        if(automatedSetting == false && manualSetting == false){
            return CIVitalOptionsNone
        }else if(automatedSetting == true && manualSetting == false){
            return CIVitalOptionsWireless
        }else if(automatedSetting == false && manualSetting == true){
            return CIVitalOptionsManual
        }else if(automatedSetting == true && manualSetting == true){
            return CIVitalOptionsBoth
        }

        return CIVitalOptionsNone
        
    }
    
    private let keychain = Keychain()
    
    /*
	Gets Devices settings from API and stores them to CISettings additionally, this function returns current device status
	*/
	func updateDeviceSettingsForCurrentCustomer(completion: (success: Bool, decommissionRequired: Bool, error: NSError?) -> Void) -> Void
    {
//		NSLog("\n\n\n\n\nDEVICE SETTINGS ARE REQUESTED\n\n\n\n\n")
		
		guard let (customerId, _, deviceId) = keychain.retrieveActivationIdentifiers() else {
			
            let error = NSError(domain: "", code: 0, userInfo: ["reason" : "Customer and/or Device IDs could not be retreived"])//TODO: change this later
            completion(success: false, decommissionRequired: false, error: error)
            return
        }
        
        self.getDeviceSettingsForCustomerID(customerId, deviceID: deviceId, success: { (status, deviceSettings) -> Void in

//			NSLog("\n\n\n\n\nDEVICE SETTINGS ARE FETCHED:\n")
			
            self.storePatientsDeviceSettings(deviceSettings)
            
            completion(success: true,
				decommissionRequired: (status == "DecommissionRequested" || status == "DecommissionAcknowledged" || status == "DecommissionStarted"),
				error: nil)
            
            }) { (error) -> Void in
                
                completion(success: false, decommissionRequired: false, error: error)
                
        }
        
    }
    
    //Saves values from DeviceSettings struct to CISettings
    private func storePatientsDeviceSettings(settings :DeviceSettings) {
		
//		NSLog("%@\n\n\n\n", settings.print())
		
        // Store Vital Options in CISettings
        let weightType = vitalOptionsTypeForSettings(automatedSetting: settings.isWeightAutomated, manualSetting: settings.isWeightManual)
        let bloodPressureType = vitalOptionsTypeForSettings(automatedSetting: settings.isBloodPressureAutomated, manualSetting: settings.isBloodPressureManual)
        let pulseOxType = vitalOptionsTypeForSettings(automatedSetting: settings.isPulseOxAutomated, manualSetting: settings.isPulseOxManual)
		let bloodGlucoseType = vitalOptionsTypeForSettings(automatedSetting: settings.isBloodGlucoseAutomated, manualSetting: settings.isBloodGlucoseManual)
		let peakFlowType = vitalOptionsTypeForSettings(automatedSetting: settings.isPeakFlowAutomated, manualSetting: settings.isPeakFlowManual)
        let temperatureType = vitalOptionsTypeForSettings(automatedSetting: settings.isTemperatureAutomated, manualSetting: settings.isTemperatureManual)
        let pedometerType = vitalOptionsTypeForSettings(automatedSetting: settings.isPedometerAutomated, manualSetting: settings.isPedometerManual)

		CISettings.setVitalOptions(CIMeasurementTypeWeight, options: weightType)
        CISettings.setVitalOptions(CIMeasurementTypeBloodPressure, options: bloodPressureType)
        CISettings.setVitalOptions(CIMeasurementTypeOxygen, options: pulseOxType)
		
        CISettings.setVitalOptions(CIMeasurementTypeBloodSugar, options: bloodGlucoseType)
		
//		if let bloodGlucoseApplication = settings.bloodGlucoseApplication {

			/*
			Convert the application data from a networking format to CIBloodGlucoseApplication and setup the settings
			*/
//			CISettings.setBloodGlucoseExternalApplicationScheme(bloodGlucoseApplication)
//		}
		
		CISettings.setVitalOptions(CIMeasurementTypePeakFlow, options: peakFlowType)
        CISettings.setVitalOptions(CIMeasurementTypeTemperature, options: temperatureType)
        CISettings.setVitalOptions(CIMeasurementTypePedometer, options: pedometerType)

        /*
		Store Pin Code
		*/
        CISettings.setPatientPinRequired(settings.isPinCodeRequired)

		/*
		Store iHealthAccount
		*/
		CISettings.setIhealthEmail(settings.iHealthAccount)
		
		/*
		Store Messaging Hub URL
		*/
		CISettings.setHubMessagingUrl(settings.messagingHubURL)
        
        if(settings.isPinCodeRequired){
            
            CISettings.setPatientPin(settings.pinCode!)
            KKPasscodeLock.sharedLock().setPasscode(settings.pinCode!)
            KKPasscodeLock.sharedLock().setPasscodeRequired(true)
            
            
        }
		else {
            
            KKPasscodeLock.sharedLock().setPasscode("")
            KKPasscodeLock.sharedLock().setPasscodeRequired(false)
        }
    }
	
	private func getDeviceSettingsForCustomerID(customerID :Int, deviceID :String, success: (status: String, deviceSettings: DeviceSettings) -> Void, failure: (error: NSError) -> Void) -> Void
    {
        
        let path = "api/\(customerID)/devices/\(deviceID)"
        
        let parameters : [String: AnyObject]? = [:]
        
        HTTPClient.sharedHTTPClient.deviceGET(path, parameters: parameters, start: nil, retry: nil,
			
            success: {
                (task: NSURLSessionDataTask, result: AnyObject?) -> Void in
                
                guard let response = result as? [String : AnyObject] else {
                    failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//TODO: change this later
                    return
                }
				
				/*
				Possible statuses are: 'NotActivated', 'Activated', 'DecommissionRequested', 'DecommissionAcknowledged', 'DecommissionStarted', 'DecommissionCompleted'
				*/
				guard let status = response["Status"] as? String else {
					failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//TODO: change this later
					return
				}
                
                guard let settings = response["Settings"] as? [String : AnyObject] else {
                    failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Invalid response"]))//TODO: change this later
                    return
                }
                
                var deviceSettings = DeviceSettings()
                
                // Is Weight Automated
                if let value = settings["IsWeightAutomated"] as? Bool {
                    
                    deviceSettings.isWeightAutomated = value
                    
                }
                
                // Is Weight Manual
                if let value = settings["IsWeightManual"] as? Bool {
                    
                    deviceSettings.isWeightManual = value
                    
                }
                
                // Is Blood Pressure Automated
                if let value = settings["IsBloodPressureAutomated"] as? Bool {
                    
                    deviceSettings.isBloodPressureAutomated = value
                    
                }
                
                // Is Blood Pressure Manural
                if let value = settings["IsBloodPressureManual"] as? Bool {
                    
                    deviceSettings.isBloodPressureManual = value
                    
                }
                
                // Is Pulse Ox Automated
                if let value = settings["IsPulseOxAutomated"] as? Bool {
                    
                    deviceSettings.isPulseOxAutomated = value
                    
                }
                
                // Is Pulse Ox Manual
                if let value = settings["IsPulseOxManual"] as? Bool {
                    
                    deviceSettings.isPulseOxManual = value
                    
                }
                
                // Is Blood Glucose Automated
                if let value = settings["IsBloodGlucoseAutomated"] as? Bool {
                    
                    deviceSettings.isBloodGlucoseAutomated = value
                    
                }
                
                // Is Blood Glucose Manual
                if let value = settings["IsBloodGlucoseManual"] as? Bool {
                    
                    deviceSettings.isBloodGlucoseManual = value
                    
                }
                
                // Is Peak Flow Automated
                if let value = settings["IsPeakFlowAutomated"] as? Bool {
                    
                    deviceSettings.isPeakFlowAutomated = value
                    
                }
                
                // Is Peak Flow Manual
                if let value = settings["IsPeakFlowManual"] as? Bool {
                    
                    deviceSettings.isPeakFlowManual = value
                    
                }
                
                // Is Temperature Automated
                if let value = settings["IsTemperatureAutomated"] as? Bool {
                    
                    deviceSettings.isTemperatureAutomated = value
                    
                }
                
                // Is Temperature Manual
                if let value = settings["IsTemperatureManual"] as? Bool {
                    
                    deviceSettings.isTemperatureManual = value
                    
                }
                
                // Is Pedometer Automated
                if let value = settings["IsPedometerAutomated"] as? Bool {
                    
                    deviceSettings.isPedometerAutomated = value
                    
                }
                
                // Is Pedometer Manual
                if let value = settings["IsPedometerManual"] as? Bool {
                    
                    deviceSettings.isPedometerManual = value
                    
                }
                
                // Is Pin Code Required
                if let value = settings["IsPinCodeRequired"] as? Bool {
                    
                    deviceSettings.isPinCodeRequired = value
                    
                    if(value == true){ //If it is required, make sure there is a valid pin-code.
                        
                        if let value = settings["PinCode"] as? String {
                            
                            deviceSettings.pinCode = value
                            
                        }else{
                            
                            failure(error: NSError(domain: "", code: 0, userInfo: ["reason" : "Pincode is required, but no valid pincode found."]))//TODO: change this later
                            
                            return
                        }
                        
                    }
                    
                }
				
				if let value = settings["iHealthAccount"] as? String {
				
					deviceSettings.iHealthAccount = value
				}
				
				if let value = settings["MessagingHubUrl"] as? String {
					
					deviceSettings.messagingHubURL = NSURL(string: value)
				}
                
                success(status: status, deviceSettings: deviceSettings)
                
                
            },
            failure: {

				(task: NSURLSessionDataTask?, error: NSError) -> Void in
                
				if let data = error.userInfo[AFNetworkingOperationFailingURLResponseDataErrorKey] as? NSData {
					if let string = String(data: data, encoding: NSASCIIStringEncoding) {
						print(string)
					}
				}
                
                failure(error: error)
                
            }
        )
    }
}
