//
//  DecommissionPresenter.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/22/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


typealias DecommissionCompletionHandler = () -> Void


class DecommissionPresenter: NSObject {

	func decommission(completion: DecommissionCompletionHandler) {

		showProgress(true)
		
		interactor.decommission {
			
			(success, error) -> Void in

			self.showProgress(false) {
                
                UIApplication.sharedApplication().applicationIconBadgeNumber = 0
                UIApplication.sharedApplication().cancelAllLocalNotifications()

				NSNotificationCenter.defaultCenter().postNotificationName(NOTIFICATION_DATA_UPDATED, object: self)
				
				completion()
			}
		}
	}

	private func showProgress(show: Bool, completion: (()->Void)? = nil) {

		NSOperationQueue.mainQueue().addOperationWithBlock {
			
			guard let rootViewController = self.rootViewController else {
				
				print("DecommissionPresenter, showProgress: can not retrieve root view controller")
				completion?()
				return
			}
			
			if show {
				
				guard self.progress == nil else {
					
					completion?()
					return
				}
				
				let progress = UIAlertController(title: nil, message: NSLocalizedString("Decommission...", comment: ""), preferredStyle: .Alert)
				rootViewController.presentViewController(progress, animated: true, completion: completion)
				self.progress = progress
			}
			else {

				/*
				Hide progress
				*/
				guard let progress = self.progress else {

					completion?()
					return
				}
				
				progress.dismissViewControllerAnimated(true) {
				
					self.progress = nil
					completion?()
				}
			}
		}
	}
	
//	private func showAlertWithError(error: NSError, dismiss: ()->Void) {
//
//		NSOperationQueue.mainQueue().addOperationWithBlock {
//			
//			guard let rootViewController = self.rootViewController else {
//				
//				print("DecommissionPresenter, showAlertWithError: can not retrieve root view controller")
//				return
//			}
//			
////			let alert =
////			
////			let action = UIAlertAction(title: "OK", style: .Cancel) {
////				
////				(action: UIAlertAction) in
////				completion()
////			}
////			alert.addAction(action)
////			
////			rootViewController.presentViewController(alert, animated: true, completion: nil)
//			
//			if show {
//				
//				guard self.alert == nil else {
//					
//					print("DecommissionPresenter, showAlertWithError: another alert is already shown")
//
//					dismiss()
//					return
//				}
//				
//				let alert = UIAlertController(title: "Decommission issues", message: error.localizedDescription, preferredStyle: .Alert)
//				rootViewController.presentViewController(progress, animated: true, completion: completion)
//				self.progress = progress
//			}
//			else {
//				
//				/*
//				Hide progress
//				*/
//				guard let progress = self.progress else {
//					
//					completion?()
//					return
//				}
//				
//				progress.dismissViewControllerAnimated(true) {
//					
//					self.progress = nil
//					completion?()
//				}
//			}
//		}
//	}
	
	private let interactor = DecommissionInteractor()
	
	private var rootViewController: UIViewController? {
		
		return CIAppDelegate.sharedDelegate().window.rootViewController
	}
	
	private var progress: UIAlertController?
//	private var alert: UIAlertController?
}
