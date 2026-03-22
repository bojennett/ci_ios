//
//  DeviceProfile.swift
//  CIFrameworkSampleApp
//
//  Created by WCJ on 2/17/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit


public struct SupportedDeviceProfile {
    static let bpcuff_welchallyn_surebp = "bpcuff_welchallyn_surebp"
    static let weightscale_welchallyn_rpmscale100 = "weightscale_welchallyn_rpmscale100"
    static let pulseox_nonin_3230 = "pulseox_nonin_3230"
    //static let bpcuff_welchallyn_rpm100 = "bpcuff_welchallyn_rpm100"
    //static let bpcuff_AnD_UA651 = "bpcuff_AnD_UA651"
    //static let weightscale_AnD_UC321 = "weightscale_AnD_UC321"
    //static let weightscale_AnD_UC352 = "weightscale_AnD_UC352"
    //static let spirometer_spirobank_smart = "spirometer_spirobank_smart"
}

public enum TokenValidationErrorCode: Int {
    case noError = 0,
    deviceProfileIDNotSupported = 1,
    deviceTypeCorrupted = 2,
    deviceTypeNotSupported = 3,
    deviceTypeDoesNotMatchProfileID = 4,
    authenticationFailed = 5,
    missingTokenElements = 6,
    deviceTypeNotSpecified = 7,
    deviceProfileIDNotInProvisioningProfile = 8,
    peripheralTokenCorrupted = 9
}

// similar to a printer profile in a desktop OS - there will be one to describe each supported device configuration
public class DeviceProfile: NSObject {
    
    var identifier:String
    var deviceType:MeasurementDeviceType
    var label:String
    var manufacturer:String
    var model:String
    
    required public init (id:String, type:MeasurementDeviceType, label:String, manufacturer:String, model:String) {
        self.identifier = id
        self.deviceType = type
        self.label = label
        self.manufacturer = manufacturer
        self.model = model
    }
}


// token handed to app client defining device connectivity
struct PeripheralToken: Codable {
    var profileID:String = ""
    var deviceType:MeasurementDeviceType = MeasurementDeviceType.undefined
    var mac = ""    // when MAC is not specified, an empty string is passed
    var authentication:String = "TBD"
}
    
class PeripheralTokenWrapper: NSObject {
    
    var token:PeripheralToken!
    // var other properties for internal use

    required public init (content:Data) {
        
        self.token = PeripheralTokenWrapper.decodePeripheralToken(token: content)
    }

    class func validatePeripheralToken (token:Data, patientProfile:PatientProvisioningProfile?) -> TokenValidationErrorCode {
        
        let peripheralToken = PeripheralTokenWrapper.decodePeripheralToken(token: token)
        
        guard let unwrapped = peripheralToken else {
            return .peripheralTokenCorrupted
        }
        
        // TODO: authenticate
        
        if !(unwrapped.deviceType == MeasurementDeviceType.bpcuff || unwrapped.deviceType == MeasurementDeviceType.pulseox || unwrapped.deviceType == MeasurementDeviceType.weightscale) {
            return TokenValidationErrorCode.deviceTypeNotSupported
        }

        let supportedDevices:DeviceProfileList = DeviceProfileList()
        supportedDevices.addAllSupportedDevices()
        
        if !supportedDevices.hasDevice(withID: unwrapped.profileID) {
            return TokenValidationErrorCode.deviceProfileIDNotSupported
        }

        if let patProfile = patientProfile {
            if !(patProfile.deviceProfiles.hasDevice(withID: unwrapped.profileID)) {
                return TokenValidationErrorCode.deviceProfileIDNotInProvisioningProfile
            }
            
            let tokenProfileDeviceType = patProfile.deviceProfiles.getDevice(withID: unwrapped.profileID)
            if !(tokenProfileDeviceType!.deviceType == unwrapped.deviceType) {
                return TokenValidationErrorCode.deviceTypeDoesNotMatchProfileID
            }
        }

        return TokenValidationErrorCode.noError
    }

    class func decodePeripheralToken (token:Data) -> PeripheralToken? {
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let decodedPeripheralToken = try decoder.decode(PeripheralToken.self, from: token)
            return decodedPeripheralToken
        } catch {
            return nil
        }
    }
    
    class func createPeripheralToken (byProfileID:String) -> PeripheralToken? {
        
        var token:PeripheralToken = PeripheralToken()
        token.mac = ""
        token.authentication = "TBD"
        
        switch byProfileID {
        case SupportedDeviceProfile.bpcuff_welchallyn_surebp:
            token.deviceType = .bpcuff
            token.profileID = byProfileID
            
        case SupportedDeviceProfile.weightscale_welchallyn_rpmscale100:
            token.deviceType = .bpcuff
            token.profileID = byProfileID
            
        case SupportedDeviceProfile.pulseox_nonin_3230:
            token.deviceType = .bpcuff
            token.profileID = byProfileID
            
        default:
            // nothing
            let _ = 3
        }
        return token
    }
}

public class DeviceProfileList: NSObject {
    
    var devices:[DeviceProfile] = []

    func addDevice(byProfileID:String) -> Bool {
        
        var added:Bool = true
        switch byProfileID {
        case SupportedDeviceProfile.bpcuff_welchallyn_surebp:
            let device1 = DeviceProfile(id: SupportedDeviceProfile.bpcuff_welchallyn_surebp, type: .bpcuff, label: "Welch Allyn SureBP Cuff", manufacturer: "welch allyn", model: "H BP100SBP")
            self.devices.append(device1)
        case SupportedDeviceProfile.weightscale_welchallyn_rpmscale100:
            let device2 = DeviceProfile(id: SupportedDeviceProfile.weightscale_welchallyn_rpmscale100, type: .weightscale, label: "Welch Allyn Weight Scale", manufacturer: "welch allyn", model: "RPM Scale100")
            self.devices.append(device2)
        case SupportedDeviceProfile.pulseox_nonin_3230:
            let device3 = DeviceProfile(id: SupportedDeviceProfile.pulseox_nonin_3230, type: .pulseox, label: "Nonin Pulse Oximiter 3230", manufacturer: "nonin", model: "3230")
            self.devices.append(device3)
        default:
            // nothing
            added = false
        }
        return added
    }
    
    func addAllSupportedDevices () {
        // hard code list of devices supported in this version of the sdk
        let _ = self.addDevice(byProfileID: SupportedDeviceProfile.bpcuff_welchallyn_surebp)
        let _ = self.addDevice(byProfileID: SupportedDeviceProfile.weightscale_welchallyn_rpmscale100)
        let _ = self.addDevice(byProfileID: SupportedDeviceProfile.pulseox_nonin_3230)
    }
    
    func hasDevice(withID:String) -> Bool {
        var found:Bool = false
        found = self.devices.contains{$0.identifier == withID}
        return found
    }
    
    func getDevice(withID:String) -> DeviceProfile? {
        return self.devices.first{$0.identifier == withID}
    }
    
    func getDevice(atIndex:Int) -> DeviceProfile? {
        return self.devices[atIndex]
    }
}

