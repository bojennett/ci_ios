//
//  SynchronizationNetworkManager.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class SynchronizationNetworkManager: NSObject {
	
	func requestPatientWithCustomerId(customerId: Int, patientId: String, handler: (success: Bool, patient: Patient?, error: NSError?) -> Void) -> Void {
		
		patientManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: {
			
			(success: Bool, patient: Patient?, error: NSError?) in
			
			if success {
				handler(success: true, patient: patient, error: nil)
			}
			else {
				handler(success: false, patient: nil, error: error)
			}
		})
	}
	
	private let patientManager = PatientNetworkManager()
}
