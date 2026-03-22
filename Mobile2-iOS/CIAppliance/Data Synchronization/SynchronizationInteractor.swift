//
//  SynchronizationInteractor.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


protocol SynchronizationInteractorDelegate : NSObjectProtocol {

	func synchroniationInteractor(interactor: SynchronizationInteractor, didSynchronizeDataWithStatus success: Bool, dataIsNew newData: Bool?, decommissionRequired: Bool?, error: NSError?) -> Void
}


class SynchronizationInteractor: NSObject {
	
	typealias RequestCompletionHandler = (success: Bool, newData: Bool?, error: NSError?) -> Void
	typealias RequestDeviceSettingsCompletionHandler = (success: Bool, newData: Bool?, decommissionRequired: Bool?, error: NSError?) -> Void
	typealias RequestsCompletionHandler = (success: Bool, newData: Bool?, decommissionRequired: Bool?, errors: [NSError]) -> Void
	
	init(isolationQueue anIsolationQueue: NSOperationQueue, persistenceBackgroundProcessingQueue: NSOperationQueue) {
		
		isolationQueue = anIsolationQueue
		calendarInteractor = CalendarInteractor(persistenceBackgroundProcessingQueue: persistenceBackgroundProcessingQueue)
		
		super.init()
	}
	
	//MARK:- Overall synchronization
	
	func scheduleSynchronization
        () {

		let schedule = {

			assert(NSThread.isMainThread(), "must be the main thread")
			
			if self.synchronizationTimer == nil {
				
				self.synchronizationTimer = NSTimer.scheduledTimerWithTimeInterval(60.0 * 5.0, target: self, selector: #selector(self.onSynchronizationTimer), userInfo: nil, repeats: true)
			}
		}
		
		/*
		The timer must be handled on the main thread only
		*/
		if NSThread.isMainThread() {
			
			schedule()
		}
		else {
			
			dispatch_sync(dispatch_get_main_queue()) {
				schedule()
			}
		}
	}
	
	func unscheduleSynchronization() {

		invalidateSynchronizationTimer()
	}
	
	private func invalidateSynchronizationTimer() {
		
		let invalidate = {
			
			self.synchronizationTimer?.invalidate()
			self.synchronizationTimer = nil
		}
		
		/*
		The timer must be handled on the main thread only
		*/
		if NSThread.isMainThread() {
			
			invalidate()
		}
		else {
			
			dispatch_sync(dispatch_get_main_queue()) {
				invalidate()
			}
		}
	}
	
	func onSynchronizationTimer() {
		
		/*
		Do full synchronization by timer we are on the main thread here
		*/
		synchronizeData(completion: nil)
	}

	func synchronizeData(completion externalCompletion: RequestsCompletionHandler?) {

		let closure = {
			
			(operationCompletion: Void->Void) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			/*
			Internal (non-optional) completion handler
			*/
			let internalCompletion: RequestsCompletionHandler = {
				
				(success, newData, decommissionRequired, errors) -> Void in
				
				/*
				Synchronization is finished. Firstly, call either the external completion handler or the delegate
				*/
				if let externalCompletion = externalCompletion {
					
					externalCompletion(success: success, newData: newData, decommissionRequired: decommissionRequired, errors: errors)
				}
				else {
					
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: decommissionRequired, error: errors.last)
				}
				
				/*
				Now call the closure operation's completion handler
				*/
				operationCompletion()
			}
			
			/*
			The synchronization itself
			*/
			guard let _ = self.keychain.retrieveActivationIdentifiers() else {
				
				internalCompletion(success: false, newData: false, decommissionRequired: false, errors: [NSError(domain: "", code: 0, userInfo: ["reason" : "unable to retrieve credentials"])])
				return
			}
			
			var errors :[NSError] = []
			
			var numberOfRequests = 0
			var completedRequests = 0
			
			var decommissionRequired: Bool?
			
			/*
			Synchronization results handler. Regardless of success for fail, increase completed requests counter and append any errors to array, if final request call main completion block
			*/
			let handleCompletedRequests = {
				
				(error: NSError?) -> Void in
				
	//			assert(NSThread.isMainThread(), "must be the main thread")
				
				if let error = error {
					errors.append(error)
				}
				
				completedRequests += 1
				
				if(completedRequests >= numberOfRequests) {
					
					internalCompletion(success: errors.count == 0, newData: true, decommissionRequired: decommissionRequired, errors: errors)
					
					/*
					Decrement operations counter
					*/
					self.manageBusy(retain: false)
				}
			}
			
			/*
			Increment operations counter
			*/
			self.manageBusy(retain: true)
			
			/*
			Do the actual synchronization.
			Fetch the Patient Data first
			*/
			self.fetchPatientDataInternal {
				
				(success, newData, error) -> Void in
				
				numberOfRequests = 6
				
				//Fetch Patient Schedule
				self.fetchPatientScheduleInternal {
					
					(success, newData, error) -> Void in
					handleCompletedRequests(error)
				}
				
				//Fetch Patient Thresholds
				self.fetchPatientThresholdInternal {
					
					(success, newData, error) -> Void in
					handleCompletedRequests(error)
				}
				
				//Fetch Patient Device Settings
				self.fetchPatientDeviceSettingsInternal {
					
					(success, newData, decommissionReq, error) -> Void in
					
					decommissionRequired = decommissionReq
					handleCompletedRequests(error)
				}
				
				// Device Checkin
				self.deviceCheckInInternal {
					
					(success, newData, error) -> Void in
					handleCompletedRequests(error)
				}
				
				// Upload Vitals
				self.uploadPendingVitalsInternal {
					
					(success, newData, error) -> Void in
					handleCompletedRequests(error)
				}
				
				//Upload Health sessions
				self.uploadPendingHealthSessionsInternal {
					
					(success, newData, error) -> Void in
					handleCompletedRequests(error)
				}
			}
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Data Synchronization"
		isolationQueue.addOperation(operation)
	}
	
	private var synchronizationTimer: NSTimer?
		
	//MARK:- Synchronizing of particular data

	func fetchPatientData(completion: RequestCompletionHandler?) {

		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
		
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					completion(success: success, newData: newData, error: error)
				}
				else {
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: false, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.fetchPatientDataInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Patient Data Fetching"
		isolationQueue.addOperation(operation)
	}
    
    func fetchPatientSchedule(completion: RequestCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					completion(success: success, newData: newData, error: error)
				}
				else {
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: false, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.fetchPatientScheduleInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Patient Schedule Fetching"
		isolationQueue.addOperation(operation)
    }
	
    func fetchPatientThreshold(completion: RequestCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					completion(success: success, newData: newData, error: error)
				}
				else {
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: false, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.fetchPatientThresholdInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Patient Thresholds Fetching"
		isolationQueue.addOperation(operation)
    }
	
    func fetchPatientDeviceSettings(completion: RequestDeviceSettingsCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, decommissionRequired: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					completion(success: success, newData: newData, decommissionRequired: decommissionRequired, error: error)
				}
				else {
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: decommissionRequired, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.fetchPatientDeviceSettingsInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Patient Device Settings Fetching"
		isolationQueue.addOperation(operation)
    }
	
    func deviceCheckIn(completion :RequestCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					completion(success: success, newData: newData, error: error)
				}
				else {
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: false, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.deviceCheckInInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Device Check In"
		isolationQueue.addOperation(operation)
    }

	func uploadPendingHealthSessions(completion: RequestCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			self.uploadPendingHealthSessionsInternal {
				
				(success, newData, error) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				completion?(success: success, newData: newData, error: error)
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Uploading Pending Health Sessions"
		isolationQueue.addOperation(operation)
    }
    
    func uploadPendingVitals(completion: RequestCompletionHandler?) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		let closure = {
			
			(operationCompletion: Void->Void) in
			
			self.manageBusy(retain: true)
			
			/*
			Define finalization closure use completion if it's available, otherwise try to use delegate
			*/
			let finalizeWithSuccess = {
				
				(success: Bool, newData: Bool?, error: NSError?) -> Void in
				
				assert(NSThread.isMainThread(), "must be the main thread")
				
				if let completion = completion {
					
					completion(success: success, newData: newData, error: error)
				}
				else {
					
					self.delegate?.synchroniationInteractor(self, didSynchronizeDataWithStatus: success, dataIsNew: newData, decommissionRequired: false, error: error)
				}
				
				operationCompletion()
				
				self.manageBusy(retain: false)
			}
			
			self.uploadPendingVitalsInternal(finalizeWithSuccess)
		}
		
		let operation = CIAsyncronousOperation(closure: closure)
		operation.name = "Uploading Pending Vitals"
		isolationQueue.addOperation(operation)
    }
	
	weak var delegate: SynchronizationInteractorDelegate?
	
	//MARK:- Managing operations
	
	func waitUntilAllOperationFinished() {
		
		dispatch_semaphore_wait(self.busySemaphore, DISPATCH_TIME_FOREVER)
		dispatch_semaphore_signal(self.busySemaphore)//we don't actually need the 'busy resource' - all we needed is the signal of completion of all operations, and we've just got it, so just release the semaphore
	}
	
	//MARK:- Other
	
	private func manageBusy(retain retain: Bool) {
		
		/*
		WARNING: EACH CALL TO 'manageBusy(true)' MUST BE PAIRED WITH 'manageBusy(false)', OTHERWISE THE RESULTS ARE UNPREDICTABLE!
		*/
		if retain {
			
			var wasFree: Bool!
			
			dispatch_sync(serialQueue) {
				
				() -> Void in
				wasFree = self.busyCounter == 0
				self.busyCounter += 1

			}
			
			if wasFree! {
				
				/*
				'busySemaphore' is guaranteed to be available at this point, so no waiting is actually performed
				*/
				dispatch_semaphore_wait(busySemaphore, DISPATCH_TIME_FOREVER)
			}
		}
		else {
			
			var becameFree: Bool!
			
			dispatch_sync(serialQueue) {
				
				() -> Void in
				self.busyCounter -= 1
				becameFree = self.busyCounter == 0
			}
			
			if becameFree! {
				
				dispatch_semaphore_signal(busySemaphore)
			}
		}
	}

	/*
	A tmp solution that allows to "wait" until all current synchronization processes are done
	*/
	private var busyCounter = 0//if this counter is greater than zero it means some operation is in progress, not necessarily the synchronization
	private var busySemaphore = dispatch_semaphore_create(1)
	private lazy var serialQueue = dispatch_queue_create("com.HHSynchronizationInteractor.LockQueue", DISPATCH_QUEUE_SERIAL)//used in order to distinction access to 'busy' and 'synchronizing' flags

	private let keychain = Keychain()
	private let networkManager = SynchronizationNetworkManager()
	private let persistenceManager = SynchronizationPersistenceManager()
    private let configurationInteractor = ConfigurationInteractor()
    private let patientConfiguration = PatientConfiguration()
    private let customerNetworkManager = CustomerNetworkManager()
    private let vitalsInteractor = VitalsInteractor()
	private let calendarInteractor: CalendarInteractor
	private let isolationQueue: NSOperationQueue
}

//MARK:- Internal fetches

private extension SynchronizationInteractor {
	
	func fetchPatientDataInternal(completion: RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve customer and patient IDs of the registered patient
		*/
		guard let (customerId, patientId, _) = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: false, newData: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Device is not activated"]))//TODO: refactor this later
			return
		}
		
		/*
		Request the patient
		*/
		networkManager.requestPatientWithCustomerId(customerId, patientId: patientId, handler: {
			
			(success: Bool, patient: Patient?, error: NSError?) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			if success {
				
				/*
				Persist the patient
				*/
				var changed = false
				self.persistenceManager.savePatient(patient!, changed: &changed)
				completion(success: true, newData: changed, error: nil)
			}
			else {
				completion(success: false, newData: nil, error: error)
			}
		})
	}
	
	func fetchPatientScheduleInternal(completion: RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve customer and patient IDs of the registered patient
		*/
		guard let _ = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: false, newData: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Device is not activated"]))//TODO: refactor this later
			return
		}
		
		/*
		Request the schedule . store
		*/
		self.calendarInteractor.retrieveAndUpdateCalendar {
			
			(calendarChanged: Bool) in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			if calendarChanged {
				
				CIHealthSessionManager.sharedManager.unsafeUpdateCalendarEventOccurrences {
					
					(occurrences: [CICalendarEventOccurrence]) in
					completion(success: true, newData: true, error: nil)
				}
			}
			else {
				completion(success: true, newData: false, error: nil)
			}
		}
        
        self.calendarInteractor.RetrieveDefaultHealthSession{
        
            (hasDefaultSession: Bool) in
            
            assert(NSThread.isMainThread(), "must be the main thread")

            if hasDefaultSession
            {
                completion(success: hasDefaultSession, newData: true, error: nil)
            }
            else {
                completion(success: true, newData: false, error: nil)
            }

         }
        
     // End of fetching default and scheduled sessions
        
	}
	
	func fetchPatientThresholdInternal(completion: RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Request the thresholds . store.
		*/
		self.configurationInteractor.updateThresholdsForUser { (success, error) -> Void in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			completion(success: success, newData: true, error: error)
		}
	}
	
	func fetchPatientDeviceSettingsInternal(completion: RequestDeviceSettingsCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		self.patientConfiguration.updateDeviceSettingsForCurrentCustomer {
			
			(success, decommissionRequired, error) -> Void in
			
			assert(NSThread.isMainThread(), "must be the main thread")
			
			completion(success: success, newData: true, decommissionRequired: decommissionRequired, error: error)
		}
	}
	
	func deviceCheckInInternal(completion :RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		/*
		Retrieve customer and patient IDs of the registered patient
		*/
		guard let (customerId, _, deviceId) = keychain.retrieveActivationIdentifiers() else {
			
			completion(success: false, newData: nil, error: NSError(domain: "", code: 0, userInfo: ["reason" : "Device is not activated"]))//TODO: refactor this later
			return
		}
		
		self.customerNetworkManager.checkInWithCustomer(customerId, deviceId: deviceId) { (success, error) -> Void in
			completion(success: success, newData: true, error: error)
		}
	}
	
	func uploadPendingHealthSessionsInternal(completion: RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		CIHealthSessionManager.sharedManager.uploadPendingHealthSessions {
			
			(success, newData, error) -> Void in
			
		//	assert(NSThread.isMainThread(), "must be the main thread")
			
			completion(success: success, newData: newData, error: error)
		}
	}
	
	func uploadPendingVitalsInternal(completion: RequestCompletionHandler) {
		
		assert(NSThread.isMainThread(), "must be the main thread")
		
		vitalsInteractor.uploadPendingMeasurements {

			(success, uploadedMeasurementIDs, errors) -> Void in
		
			assert(NSThread.isMainThread(), "must be the main thread")
			
			completion(success: success, newData: uploadedMeasurementIDs.count > 0, error: errors.first)
		}
	}
}
