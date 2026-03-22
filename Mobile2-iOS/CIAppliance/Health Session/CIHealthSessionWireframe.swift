//
//  CIHealthSessionWireframe.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 2/4/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation
import AVKit

@objc
protocol CIHealthSessionWireframe {
	
	/**
	Builds the view controller to use for a given type of protocol element and pushes it into navigation stack
	
	- Parameter type: the protocol element type
	- Parameter answerType: the protocol question type
	- Parameter presenter: health session presenter
	- Parameter interactor: health session interactor
	- Parameter navigationController: navigation controller to use
	
	- Returns: CIHealthSessionBaseViewController that has been pushed into navigation stack, or nil
	*/
	func showScreenForType(type: String, answerType: String?, withPresenter: CIHealthSessionPresenter, interactor:CIHealthSessionInteractor?, navigationController: UINavigationController)

	func showScreen(viewController: UIViewController, withNavigationController navigationController: UINavigationController)
	
	/**
	Presents a video controller modally
	*/
	func presentVideoControllerWithPresentingViewController(presentingViewController: UIViewController, setup: (AVPlayerViewController) -> Void)
	
	/**
	Presents an arbitrary view controller modally
	*/
	func presentViewController(viewController: UIViewController, withPresentingViewController presentingViewController: UIViewController)
}
