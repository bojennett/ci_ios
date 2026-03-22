//  AnDdeviceMeasurment.swift
//  CIAppliance
//
//  Created by Barath Vijayaraghavan on 2/16/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import Foundation


@objc protocol AndDeviceMeasurment: class {
    
    func AndDeviceMeasurmentCaptured(measurment:CIMeasurement)
    
}
