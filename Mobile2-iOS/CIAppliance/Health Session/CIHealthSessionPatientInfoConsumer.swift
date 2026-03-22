//
//  CIHealthSessionPatientInfoConsumer.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 2/4/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

@objc
protocol CIHealthSessionPatientInfoConsumer {
	
	var patientDelegate: CIHealthSessionPatientInfoDelegate? { get set }

}