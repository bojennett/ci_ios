//
//  AliveCor.swift
//  CICommonDeviceSDK
//
//  Created by Joseph A. Bennett on 5/6/21.
//  Copyright © 2021 Care Innovations. All rights reserved.
//

import Foundation
import AliveCorKitLite

class AliveCor: CICommonDevice {
	
	internal var aliveCorKitController: acMonitor?
	
	internal var mDeviceType	= ACKDeviceType.mobile
	internal var mLeadsConfig	= ACKLeadsConfig.single
	internal var mDuration		= 30
	internal var mFilterType	= ACKFilterType.original


	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	override func measure(_ attributes: String, uom: CIUoM) {
		super.measure(attributes, uom: uom)
		
		aliveCorKitController = acMonitor()
		
		ACKManager.sharedInstance().checkStatus { (error, configuration) in
			if let error = error {
				log.e ("Error checking status from ACKManager: \(error.localizedDescription)")
				self.measurementFailure?(.initializationError)
			}
			else {
				var aOK	= true
				
				if let attributes = self.pAttributes {
					if let custom = attributes[CIAttributeKeys.custom.rawValue] {
						if let test = custom["deviceType"]	{ self.mDeviceType	= ACKDeviceType(rawValue: test) }
						else { aOK = false }
						
						if let test = custom["leadsConfig"] {
							if let testInt = Int(test) {
								if let leadsConfig = ACKLeadsConfig(rawValue: testInt) {
									self.mLeadsConfig = leadsConfig
								}
								else { aOK = false }
							}
							else { aOK = false }
						}
						else { aOK = false }

						if let test = custom["duration"]	{
							if let testInt = Int(test) { self.mDuration = testInt }
							else { aOK = false }
						}
						else { aOK = false }

						if let test = custom["filterType"]	{
							if let testInt = Int(test) {
								if let filterType = ACKFilterType(rawValue: testInt) {
									self.mFilterType = filterType
								}
								else { aOK = false }
							}
							else { aOK = false }
						}
						else { aOK = false }
					}
				}
				else { aOK = false }
				
				if (aOK) {
					DispatchQueue.main.async {
						self.mPresentEcgRecordingController()
					}
				}
				else {
					self.measurementFailure?(.initializationError)
				}
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	internal func mPresentEcgRecordingController() {
		if let controller = aliveCorKitController {
			
			controller.done		= { measurement in
				self.pMeasurements.append(measurement)
				do {
					let jsonData = try JSONEncoder().encode(self.pMeasurements)
					if let jsonString = String(data: jsonData, encoding: .utf8) {
						self.measurementSuccess?(jsonString, true)
					}
					else { self.measurementFailure?(.noMeasurement) }
				}
				catch { self.measurementFailure?(.noMeasurement) }
			}
			
			controller.canceled	= {
				self.measurementFailure?(.cancelled)
			}
			
			controller.failed	= {
				self.measurementFailure?(.noMeasurement)
			}
			
            let window: UIWindow?
            if #available(iOS 13.0, *) {
                window = UIApplication.shared.connectedScenes
                    .filter({$0.activationState == .foregroundActive})
                    .map({$0 as? UIWindowScene})
                    .compactMap({$0})
                    .first?.windows
                    .filter({$0.isKeyWindow}).first
            } else {
                window = UIApplication.shared.keyWindow
            }
			
            if let window = window, let rootViewController = window.rootViewController {
                controller.start(deviceType: mDeviceType, leadsConfig: mLeadsConfig, filterType: mFilterType, maxDuration: mDuration, viewController: rootViewController)
			}
			else {
				log.e ("no window or root view controller available")
				self.measurementFailure?(.initializationError)
			}
		}
	}
}
