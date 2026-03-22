//
//  PatientProvisioningProfile.swift
//  CIFrameworkSampleApp
//
//  Created by WCJ on 2/18/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit

public struct ProvisioningProfile: Codable {
    var authentication:String = ""
    var patientID_Org:String = ""
    var patientID_CI:String = ""
    var organizationID:String = ""
    var expiration:Date!
    var provisionedDeviceIDs:[String] = []
}

class PatientProvisioningProfile: NSObject {
    
    var provisioningProfile:ProvisioningProfile!
    var deviceProfiles:DeviceProfileList = DeviceProfileList()
    
    func initialize(profileData:Data, logDelegate: CDLoggingProtocol?) -> CDError {
        
        var err:CDError = .noError
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let decoded = try decoder.decode(ProvisioningProfile.self, from: profileData)
            self.provisioningProfile = decoded
        } catch {
            err = .provisioningProfileFormatError
        }
        
        // TODO: authentication
        
        return err
    }

    func validate(supportedDevices:DeviceProfileList, logDelegate: CDLoggingProtocol?) -> CDError {
        
        logDelegate?.log(entry: "| Start validation of patient provisioning profile" as NSString)
        // validate expiration is fatal
        if self.provisioningProfile.expiration < Date() {
            logDelegate?.log(entry: "Expiration date in Provisioning profile (\(self.provisioningProfile.expiration)) has passed" as NSString)
            return .profileExpired
            
        }

        // validate devices
        if self.provisioningProfile.provisionedDeviceIDs.count == 0 {
            return .noPeripheralsInProvisioningProfile
        }
        for devID in self.provisioningProfile.provisionedDeviceIDs {
            if !supportedDevices.hasDevice(withID: devID) {
                logDelegate?.log(entry: "| ProfileID '\(devID)' in provisioning profile is not supported by this version of the SDK and was removed" as NSString)
            } else {
                let _ = self.deviceProfiles.addDevice(byProfileID: devID)
            }
        }
        
        // removing devices does not return an error as long as >0 devices are left in profile
        if self.deviceProfiles.devices.count <= 0 {
            return .allPeripheralsRemovedFromProvisioningProfile
        }
        return .noError
    }

}
