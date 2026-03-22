//
//  HomeNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class HomeNetworkManager: NSObject {

	func requestPatientWithCustomerId(customerId: Int, patientId: String, handler: (success: Bool, patient: Patient?) -> Void) -> Void {
		
		patientManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: {
			
			(success: Bool, patient: Patient?, error: NSError?) in
			handler(success: success, patient: patient)
		})
	}
	
	private let patientManager = PatientNetworkManager()
}
