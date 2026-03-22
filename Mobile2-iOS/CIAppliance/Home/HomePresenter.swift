//
//  HomePresenter.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 3/11/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


@objc protocol HomeModule {
	
	/**
	Present the module
	*/
	func present()
	
    
	/**
	Add a new caring note into the system
	*/
	func addCaringNote(caringNote: String)

	/**
	Handle the view loading event
	*/
	func handleViewDidLoad()
	
	/**
	Dismisses the current caring note if one exists, retrieves the next one and makes it current
	*/
	func dismissCurrentCaringNote()

	/**
	Retrieve the Patient data
	*/
	func retrievePatient(completion: (Patient?)->Void)
}


extension HomePresenter: HomeModule {
	
	func present() {

		let viewController = homeViewController ?? instantiateHomeViewController()
		rootViewController?.viewControllers = [viewController]
	}
	
    func presentonActivationConfirmation() -> () {
        
        let storyboard = UIStoryboard(name:"Main", bundle:nil)
        
        _ = storyboard.instantiateViewControllerWithIdentifier("CIActivationConfirmationViewController") as! CIActivationConfirmationViewController
        
    }

	func addCaringNote(caringNote: String) {
		
		interactor.addCaringNote(caringNote)
		
		if let viewController = homeViewController where viewController.caringNote == nil {
			
			viewController.caringNote = caringNote
		}
	}
	
	func handleViewDidLoad() {
		
		guard let viewController = homeViewController else {
			
			assertionFailure("Can not handle view loading event while the controller isn't instantiated")
			return
		}
		
		if viewController.caringNote == nil {
			
			viewController.caringNote = interactor.retrieveCurrentCaringNote()
		}
	}
	
	func dismissCurrentCaringNote() {

		guard let viewController = homeViewController else {
			
			assertionFailure("Can not handle a caring note dismissal event while the controller isn't instantiated")
			return
		}
		
		let nextCaringNote = interactor.dismissCurrentCaringNote()
		viewController.caringNote = nextCaringNote
	}
	
	func retrievePatient(completion: (Patient?)->Void) {
		
		interactor.retrievePatient(completion)
	}
}


class HomePresenter: NSObject {
	
	private let interactor = HomeInteractor()
	
	private func instantiateHomeViewController() -> CIHomeViewController {
		
		homeViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewControllerWithIdentifier("CIHomeViewController") as? CIHomeViewController
		homeViewController!.homePresenter = self
		return homeViewController!
	}
	
	private var homeViewController: CIHomeViewController?
	
	private var rootViewController: UINavigationController? {
		
		return CIAppDelegate.sharedDelegate().window.rootViewController as? UINavigationController
	}
}
