//
//  CommonDevice.swift
//  CIFrameworkSampleApp
//
//  Created by WCJ on 2/16/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit


// protocols

public protocol CDLoggingProtocol: class {
    func log(entry: NSString)
}

// shared

struct Constants {
    static let sdkVersion = "v0.9.0.1"
}

public enum CDError: Int {
    case noError = 0,
    profileExpired = 1,
    peripheralNotSupported = 2,
    noPeripheralsInProvisioningProfile = 3,
    allPeripheralsRemovedFromProvisioningProfile = 4,
    peripheralConfigError = 5,
    sdkNotInitialized = 6,
    provisioningProfileFormatError = 7,
    peripheralTokenUnreadable = 8,
    discoveryAlreadyInProgress = 9,
    measurementAlreadyInProgress = 10
}


// MARK:- CommonDevice public interface

public class CommonDevice: NSObject {
    
    private weak var logDelegate:CDLoggingProtocol? = nil
    private var discoveryObject:DeviceDiscovery? = nil
    private var measurementObject:AcquireMeasurement? = nil
    private var patientProfile:PatientProvisioningProfile! = nil
    private var initialized:Bool = false

    public func cdInitialize (provisioningProfileData: Data, loggingDelegate: CDLoggingProtocol?) -> CDError {
        
        var startupError:CDError = .noError
        let supportedDevices:DeviceProfileList = DeviceProfileList()
        supportedDevices.addAllSupportedDevices()

        self.logDelegate = loggingDelegate
        self.logDelegate?.log(entry: "| --------- cdInitialize")

        // create generic provisioning profile and call initialize to populate it with patient token
        self.patientProfile = PatientProvisioningProfile()
        startupError = self.patientProfile.initialize(profileData: provisioningProfileData, logDelegate: loggingDelegate)
        if startupError == .noError {
            startupError = self.patientProfile.validate(supportedDevices: supportedDevices, logDelegate: loggingDelegate)
        }

        self.logProfileData(allDevices:supportedDevices)
        
        if (startupError == .noError) {
            self.initialized = true
        }

        return startupError
    }
    
    public func cdValidatePeripheralToken(token:Data) -> TokenValidationErrorCode {

        self.logDelegate?.log(entry: "| --------- cdValidatePeripheralToken")
        let err = PeripheralTokenWrapper.validatePeripheralToken(token: token, patientProfile: self.patientProfile)

        return err
    }
    
    public func cdDiscoverPeripheral(deviceTypeID: String, discoveryDelegate: CDDiscoveryProtocol) -> CDError {
        
        var err:CDError!
    
        self.logDelegate?.log(entry: "| --------- cdDiscoverPeripheral")
        if (self.initialized == false) {
            err = .sdkNotInitialized
            self.logDelegate?.log(entry: "| SDK Not Initialized")
            return err
        }

        if self.discoveryObject == nil {
            self.discoveryObject = DeviceDiscovery()
            self.discoveryObject?.initialize(supportedDevices: self.patientProfile.deviceProfiles, loggingDelegate: self.logDelegate)
        }
        err = self.discoveryObject?.discover(deviceProfileID: deviceTypeID, discoveryDelegate: discoveryDelegate)
        self.logDelegate?.log(entry: "| \(err)" as NSString)
        return err
    }

    public func cdInitiateMeasurement(peripheralToken: Data, measurementDelegate: CDMeasurementProtocol) -> CDError {
        
        var err:CDError!
        
        self.logDelegate?.log(entry: "| --------- cdInitiateMeasurement")
        if (self.initialized == false) {
            err = .sdkNotInitialized
            self.logDelegate?.log(entry: "| SDK Not Initialized")
            return err
        }
        
        guard let peripheralToken = PeripheralTokenWrapper.decodePeripheralToken(token: peripheralToken) else {
            err = CDError.peripheralTokenUnreadable
            self.logDelegate?.log(entry: "| \(err)" as NSString)
            return err
        }
        
        if self.measurementObject == nil {
            self.measurementObject = AcquireMeasurement()
            self.measurementObject?.initialize(measurementDelegate: measurementDelegate, loggingDelegate: self.logDelegate)
        }
        err = self.measurementObject?.initiateMeasurement(token: peripheralToken)
        self.logDelegate?.log(entry: "| \(err)" as NSString)
        return err
    }
    
    public func cdAcceptMeasurement(measuremt:PatientMeasurement) {
        
        self.logDelegate?.log(entry: "| --------- cdAcceptMeasurement")
        self.measurementObject?.acceptMeasurement(measuremt: measuremt)
    }

    // MARK:- Utilities
    
    private func logProfileData(allDevices:DeviceProfileList) {
        
        self.logDelegate?.log(entry: "| CICommonDeviceSDK Version: \(Constants.sdkVersion)" as NSString)
        self.logDelegate?.log(entry: "| Customer Org identifier: \(self.patientProfile.provisioningProfile.organizationID)" as NSString)
        self.logDelegate?.log(entry: "| Patient identifier (customer): \(self.patientProfile.provisioningProfile.patientID_Org)" as NSString)
        self.logDelegate?.log(entry: "| Patient identifier (CI): \(self.patientProfile.provisioningProfile.patientID_CI)" as NSString)

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        dateFormatter.locale = Locale(identifier: "en_US")
        self.logDelegate?.log(entry: "| License expiration: \(dateFormatter.string(from: self.patientProfile.provisioningProfile.expiration))" as NSString)

        self.logDelegate?.log(entry: "| Upload endpoint: -none-")

        // log each peripheral supported:
        self.logDelegate?.log(entry: "| These peripherals are supported by version \(Constants.sdkVersion) of the CICommonDeviceSDK" as NSString)
        for dvc in allDevices.devices {
            self.logDelegate?.log(entry: "|    - device profile ID: \(dvc.identifier)" as NSString)
        }

        // for each peripheral in profile:
        self.logDelegate?.log(entry: "| Peripherals from profile supported by the SDK: ")
        for dvc in self.patientProfile.deviceProfiles.devices {
            self.logDelegate?.log(entry: "|    - device profile ID: \(dvc.identifier)" as NSString)
        }
        
    }
    
    deinit {
        print("deinit...")
    }

    func dummyPeripheralToken(profileID: String, deviceType: MeasurementDeviceType, mac: String, authentication: String) -> Data {
        
        let pt = PeripheralToken(profileID: profileID, deviceType: deviceType, mac: mac, authentication: authentication)
        var encodedData:Data = Data()
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            encodedData = try encoder.encode(pt)
        } catch {
            // error trying to encode the data
        }
        return encodedData
    }
    
    func dummyPatientProvisioningProfileToken() -> Data? {
        
        // **dummy profile**
        var ppp = ProvisioningProfile()
        ppp.patientID_Org = "123"
        ppp.patientID_CI = "123-123"
        ppp.organizationID = "9"
        ppp.expiration = Date(timeIntervalSinceNow: 60*60*24*100)
        ppp.provisionedDeviceIDs.append("bpcuff_welchallyn_surebp")
        ppp.provisionedDeviceIDs.append("weightscale_welchallyn_rpmscale100")
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let encodedData = try encoder.encode(ppp)
            return encodedData
        } catch {
            // error trying to encode the data
            return nil
        }
    }

}
