//
//  PatientMeasurement.swift
//  CIFrameworkSampleApp
//
//  Created by WCJ on 2/22/18.
//  Copyright © 2018 CareInnovations. All rights reserved.
//

import UIKit


public protocol CDMeasurementProtocol: class {
    func measurementProgress(progressCode: CDMeasurementProgressCode)
    func measurementFailure(errorCode: CDError)
    func measurementSuccess(measurement: PatientMeasurement)
}

public enum CDMeasurementProgressCode: Int {
    case connectingWithDevice = 0,
    measuring = 1
}

public enum MeasurementDeviceType:Int, Codable {
    case undefined=0, bpcuff=1, weightscale=2, pulseox=3, glucometer=4, spirometer=5
}

public enum MeasurementUnit: String {
    case systolic, diastolic, bpm, mmol, mgdl, farenheit, celsius, lbs, kgs, mmhg, percentage
}

public enum MeasurementValueType: String {
    case systolic, diastolic, heartrate, bloodglucose, weight, temperature, oxygensaturation
}

public enum MeasurementDataType: String {
    case integer, double
}

public class PatientMeasurement: NSObject {
    
    var measurementType:MeasurementDeviceType! = nil
    var values = [String : Any]()
    var taken:Date?
    
    init (systolic: Int, diastolic: Int, heartRate: Int, timeStamp:Date?) {
        measurementType = MeasurementDeviceType.bpcuff
        values[MeasurementValueType.systolic.rawValue] = systolic
        values[MeasurementValueType.systolic.rawValue + "units"] = MeasurementUnit.mmhg
        values[MeasurementValueType.systolic.rawValue + "datatype"] = MeasurementDataType.integer
        values[MeasurementValueType.diastolic.rawValue] = diastolic
        values[MeasurementValueType.diastolic.rawValue + "units"] = MeasurementUnit.mmhg
        values[MeasurementValueType.diastolic.rawValue + "datatype"] = MeasurementDataType.integer
        values[MeasurementValueType.heartrate.rawValue] = heartRate
        values[MeasurementValueType.heartrate.rawValue + "units"] = MeasurementUnit.bpm
        values[MeasurementValueType.heartrate.rawValue + "datatype"] = MeasurementDataType.integer
        taken = timeStamp
    }

    init (weight: Double, units:MeasurementUnit, timeStamp:Date?) {
        measurementType = MeasurementDeviceType.weightscale
        values[MeasurementValueType.weight.rawValue] = weight
        values[MeasurementValueType.weight.rawValue + "units"] = units
        values[MeasurementValueType.weight.rawValue + "datatype"] = MeasurementDataType.double
        taken = timeStamp
    }
    
    init (oxygenSaturation: Double, heartRate:Int, timeStamp:Date?) {
        measurementType = MeasurementDeviceType.pulseox
        values[MeasurementValueType.oxygensaturation.rawValue] = oxygenSaturation
        values[MeasurementValueType.oxygensaturation.rawValue + "units"] = MeasurementUnit.percentage
        values[MeasurementValueType.oxygensaturation.rawValue + "datatype"] = MeasurementDataType.double
        values[MeasurementValueType.heartrate.rawValue] = heartRate
        values[MeasurementValueType.heartrate.rawValue + "units"] = MeasurementUnit.bpm
        values[MeasurementValueType.heartrate.rawValue + "datatype"] = MeasurementDataType.integer
        taken = timeStamp
    }
}

public class AcquireMeasurement: NSObject {

    private weak var logDelegate:CDLoggingProtocol? = nil
    private weak var measurementDelegate:CDMeasurementProtocol? = nil
    private var peripheralToken:PeripheralToken! = nil
    private var measurementInProgress = false

    func initialize (measurementDelegate:CDMeasurementProtocol, loggingDelegate: CDLoggingProtocol?) {
        self.measurementDelegate = measurementDelegate
        self.logDelegate = loggingDelegate
    }
    
    func initiateMeasurement(token:PeripheralToken) -> CDError {
        self.peripheralToken = token
        
        if measurementInProgress {
            self.logDelegate?.log(entry: "| Failure to start measurement. Measurement in progress" as NSString)
            return .measurementAlreadyInProgress
        }
        
        self.measurementInProgress = true
        
        // progress (mocked)
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 0.1)) {
            self.logDelegate?.log(entry: "| ConnectingWithDevice: \(token.profileID)" as NSString)
            self.measurementDelegate?.measurementProgress(progressCode: .connectingWithDevice)
        }
        
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 3)) {
            self.logDelegate?.log(entry: "| Measuring...")
            self.measurementDelegate?.measurementProgress(progressCode: .measuring)
        }
        
//        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 3)) {
//            self.measurementDelegate?.measurementFailure(errorCode: .peripheralConfigError)
//            self.measurementInProgress = false
//        }
        
        DispatchQueue.main.asyncAfter(deadline: (DispatchTime.now() + 6)) {
            self.measurementInProgress = false
            
            var measuremt:PatientMeasurement
            
            switch self.peripheralToken.deviceType {
                
            case MeasurementDeviceType.bpcuff:
                measuremt = PatientMeasurement(systolic: 122, diastolic: 81, heartRate: 77, timeStamp: nil)
                
            case MeasurementDeviceType.weightscale:
                measuremt = PatientMeasurement(weight: 215.2, units: MeasurementUnit.lbs, timeStamp: nil)
                
            case MeasurementDeviceType.pulseox:
                measuremt = PatientMeasurement(oxygenSaturation: 97.3, heartRate: 78, timeStamp: nil)
                
            case MeasurementDeviceType.spirometer:
                // TODO
                measuremt = PatientMeasurement(systolic: 0, diastolic: 0, heartRate: 0, timeStamp: nil)
                
            case MeasurementDeviceType.glucometer:
                // TODO
                measuremt = PatientMeasurement(systolic: 0, diastolic: 0, heartRate: 0, timeStamp: nil)
                
            case MeasurementDeviceType.undefined:
                // TODO
                measuremt = PatientMeasurement(systolic: 0, diastolic: 0, heartRate: 0, timeStamp: nil)
            }
            self.measurementDelegate?.measurementSuccess(measurement: measuremt)
        }
        
        self.logDelegate?.log(entry: "Successfully initiated measurement process for \(token.profileID)" as NSString)
        return CDError.noError
    }
    
    func acceptMeasurement(measuremt:PatientMeasurement) {
        // send to MeasurementNetworkDelivery
    }
}



