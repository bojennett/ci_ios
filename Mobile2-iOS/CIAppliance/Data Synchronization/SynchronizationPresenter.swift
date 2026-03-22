//
//  SynchronizationPresenter.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


@objc enum SynchronizationEvent: Int {
	
	case Full
	case DeviceSettings
	case PatientData
	case PatientCalendar
	case PatientThresholds
}


class SynchronizationPresenter: NSObject {
	
	typealias SynchronizationCompletionHandler = (UIBackgroundFetchResult, decommissionRequired: Bool) -> Void
	
	//MARK:- Initialization
	
	init(activation deviceActivated: Bool) {

		let appDelegate = CIAppDelegate.sharedDelegate()
		interactor = SynchronizationInteractor(isolationQueue: appDelegate.isolationQueue, persistenceBackgroundProcessingQueue: appDelegate.persistenceBackgroundProcessingQueue)
		
		super.init()
		
		interactor.delegate = self
		
		if deviceActivated {
			
			interactor.scheduleSynchronization()
		}
	}
	
	/**
	This function allows to initiate uploading of pending measurements and HSs immediately
	*/
	func uploadPendintItems(completion: (success: Bool)->Void) {
		
		/*
		The completion handler with the overall success determination
		*/
		var internalSuccess = true
		var pendingRequestsCount = 2
		let serialQueue = dispatch_queue_create("com.HHSynchronizationPresenter.uploadPendingItems.LockQueue", DISPATCH_QUEUE_SERIAL)
		
		let internalCompletion = {
			
			(success: Bool, newData: Bool?, error: NSError?) in
			
			dispatch_sync(serialQueue) {
				
				() -> Void in
				
				if !success {
					print("SyncronizationPresenter uploadPendingItems: \(error!)")
				}
				
				internalSuccess = internalSuccess && success
				
				pendingRequestsCount -= 1
				if pendingRequestsCount == 0 {
					
					/*
					All requests are completed
					*/
					completion(success: internalSuccess)
				}
			}
		}
		
		/*
		Do the upload operations, in parallel
		*/
		interactor.uploadPendingVitals(internalCompletion)
		interactor.uploadPendingHealthSessions(internalCompletion)
	}
	
	/**
	This function allows to initiate uploading of pending measurements immediately
	*/
	func uploadPendintMeasurements(completion: ((success: Bool)->Void)?) {
		
		interactor.uploadPendingVitals { (success, newData, error) -> Void in
			completion?(success: success)
		}
	}
	
	//MARK:- Scheduling

	func handleActivation() {
		
//		!

		/*
		Device has just been successfully activated
		*/
		interactor.scheduleSynchronization()
		interactor.synchronizeData(completion: nil)
	}
	
	func handleDecommission() {
		
		/*
		Device has just been successfully decommissioned
		*/
		interactor.unscheduleSynchronization()
		interactor.waitUntilAllOperationFinished()
	}

	//MARK:- Deinit
	
	deinit {
		NSNotificationCenter.defaultCenter().removeObserver(self)
	}

	//MARK:- Others
	
	private let interactor: SynchronizationInteractor
}

/**
SynchronizationInteractorDelegate
*/
extension SynchronizationPresenter: SynchronizationInteractorDelegate {
	
	func synchroniationInteractor(interactor: SynchronizationInteractor, didSynchronizeDataWithStatus success: Bool, dataIsNew newData: Bool?, decommissionRequired: Bool?, error: NSError?) -> Void {

		finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: decommissionRequired, error: error, completion: nil)
	}
}

extension SynchronizationPresenter {

	//MARK:- Synchronization events
	
	func performSynchronizationForEvent(synchronizationEvent: SynchronizationEvent, withCompletion completion: SynchronizationCompletionHandler) -> Void {
		
//		!
		
		switch synchronizationEvent {
		
		case .Full:
			
			interactor.synchronizeData {
				
				(success, newData, decommissionRequired, errors: [NSError]?) in
				self.finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: decommissionRequired, error: errors?.last, completion: completion)
			}
			
		case .DeviceSettings:
			
			interactor.fetchPatientDeviceSettings {
				
				(success, newData, decommissionRequired, error) -> Void in
				self.finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: decommissionRequired, error: error, completion: completion)
			}
			
		case .PatientData:
			
			interactor.fetchPatientData {
				
				(success, newData, error) -> Void in
				self.finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: nil, error: error, completion: completion)
			}
		
		case .PatientCalendar:
			
			interactor.fetchPatientSchedule {
				
				(success, newData, error) -> Void in
				self.finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: nil, error: error, completion: completion)
			}

		case .PatientThresholds:
			
			interactor.fetchPatientThreshold {
				
				(success, newData, error) -> Void in
				self.finalizeDataSynchronizationWithSuccess(success, newData: newData, decommissionRequired: nil, error: error, completion: completion)
			}
		}
	}
	
	private func finalizeDataSynchronizationWithSuccess(success: Bool, newData: Bool?, decommissionRequired: Bool?, error: NSError?, completion: SynchronizationCompletionHandler?) {
		
		let dataIsNew = newData != nil ? newData! : false
		let decommission = decommissionRequired != nil ? decommissionRequired! : false
		
		if !success {
			
			print("SyncronizationPresenter finalizeDataSynchronizationWithSuccess: \(error)")
			completion?(.Failed, decommissionRequired: decommission)
		}
		else if dataIsNew {

			NSNotificationCenter.defaultCenter().postNotificationName(NOTIFICATION_DATA_UPDATED, object: self)
			
			completion?(.NewData, decommissionRequired: decommission)
		}
		else {
			
			NSNotificationCenter.defaultCenter().postNotificationName(NOTIFICATION_DATA_UPDATED, object: self)
			completion?(.NoData, decommissionRequired: decommission)
		}
	}
}
