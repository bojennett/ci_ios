//
//  DeviceDiscovery.swift
//  CIFrameworkSampleApp
//
//  Created by WCJ on 2/17/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit


public protocol CDDiscoveryProtocol: class {
    func discoveryProgress(progressCode: CDDiscoveryProgressCode)
    func discoveryFailure(errorCode: CDError)
    func discoverySuccess(token: Data)
}

public enum CDDiscoveryProgressCode: Int {
    case lookingForPeripheral = 0,
    foundPeripheral = 1,
    configuringPeripheral = 2
}


class DeviceDiscovery: NSObject {

    private weak var logDelegate:CDLoggingProtocol? = nil
    private weak var discoveryDelegate:CDDiscoveryProtocol? = nil
    private var supportedDevices:DeviceProfileList! = nil
    private var discoveryInProgress = false

    func initialize (supportedDevices:DeviceProfileList, loggingDelegate: CDLoggingProtocol?) {
        
        self.logDelegate = loggingDelegate
        self.supportedDevices = supportedDevices
    }
    
    func discover(deviceProfileID: String, discoveryDelegate: CDDiscoveryProtocol) -> CDError {
        
        self.discoveryDelegate = discoveryDelegate
        
        if discoveryInProgress {
            self.logDelegate?.log(entry: "| Failure to start discovery. Discovery already in progress" as NSString)
            return .discoveryAlreadyInProgress
        }
        
        self.discoveryInProgress = true
        
        // if peripheral not supported...
        guard let device = self.supportedDevices.getDevice(withID: deviceProfileID) else {
            self.logDelegate?.log(entry: "*error* Attempt to discover device with profile ID \(deviceProfileID). This profileID not supported by Provisioning profile and/or SDK version \(Constants.sdkVersion)" as NSString)
            return .peripheralNotSupported
        }
        
        // peripheral discovery process
        
        // progress (mocked)
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 0.1)) {
            self.logDelegate?.log(entry: "| lookingForPeripheral: \(deviceProfileID)" as NSString)
            self.discoveryDelegate?.discoveryProgress(progressCode: .lookingForPeripheral)
            let _ = device
        }
        
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 2)) {
            self.discoveryDelegate?.discoveryProgress(progressCode: .foundPeripheral)
        }
        
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 3)) {
            self.discoveryDelegate?.discoveryProgress(progressCode: .configuringPeripheral)
        }
        
//        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 7)) {
//            self.discoveryDelegate?.discoveryFailure(errorCode: .peripheralConfigError)
//            self.discoveryInProgress = false
//        }
        
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 7)) {
            
            let pt:PeripheralToken? = PeripheralTokenWrapper.createPeripheralToken(byProfileID: "bpcuff_welchallyn_surebp")
            
            self.discoveryInProgress = false
            if let tok = pt {
                var encodedData:Data = Data()
                
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .iso8601
                
                do {
                    encodedData = try encoder.encode(tok)
                    self.discoveryDelegate?.discoverySuccess(token: encodedData)
                } catch {
                    // error trying to encode the data
                    self.discoveryDelegate?.discoveryFailure(errorCode: .peripheralConfigError)
                }
            } else {
                self.discoveryDelegate?.discoveryFailure(errorCode: .peripheralConfigError)
            }
        }
        
        self.logDelegate?.log(entry: "Successfully initiated discovery process for \(deviceProfileID)" as NSString)
        return .noError
    }
    
}
