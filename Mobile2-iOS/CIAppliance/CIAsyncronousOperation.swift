//
//  CIAsyncronousOperation.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 7/7/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//


//MARK:- Initialization

class CIAsyncronousOperation: NSOperation {

	init(closure aClosure: (Void->Void)->Void) {
		
		closure = aClosure
	}
	
	private func isInProgress() -> Bool {
		
		var result: Bool!
		
		dispatch_sync(statusIsolationQueue) {
			
			[unowned self] in
			result = self.inProgress
		}
		
		return result
	}
	
	private func setInProgress(value: Bool) {

		willChangeValueForKey("isExecuting")

		dispatch_barrier_sync(self.statusIsolationQueue) {

			[unowned self] in
			self.inProgress = value
		}

		didChangeValueForKey("isExecuting")
	}
	
	private func isDone() -> Bool {
		
		var result: Bool!
		
		dispatch_sync(statusIsolationQueue) {
			
			[unowned self] in
			result = self.done
		}
		
		return result
	}
	
	private func setDone(value: Bool) {

		willChangeValueForKey("isFinished")

		dispatch_barrier_sync(self.statusIsolationQueue) {
			
			[unowned self] in
			self.done = value
		}

		didChangeValueForKey("isFinished")
	}
	
	private let closure: (completion: Void->Void) -> Void
	
	private var inProgress = false
	private var done = false

	private let statusIsolationQueue = dispatch_queue_create("CIAsyncronousOperation Status Isolation queue", DISPATCH_QUEUE_CONCURRENT);
}

//MARK:- Implementation

extension CIAsyncronousOperation {

	override func start() {

		print("operation start: %@", name)
		setInProgress(true)

		NSOperationQueue.mainQueue().addOperationWithBlock {

			self.closure {

				print("operation finish: %@", self.name)
				self.setInProgress(false)
				self.setDone(true)
			}
		}
	}
	
	override var asynchronous: Bool {
		return true
	}
	
	override var executing: Bool {
		return self.isInProgress()
	}
	
	override var finished: Bool {
		return self.isDone()
	}
}
