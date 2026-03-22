//
//  CIHealthHarmonySessionWireframe.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 2/4/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation
import AVKit


@objc
class CIHealthHarmonySessionWireframe: NSObject, NSCoding, CIHealthSessionWireframe {
	
	//MARK:- State Restoration
	
	/*
	We have to override these initializers in order to make them available - initializers in Swift are not inherited by default
	*/
	override init() {
		super.init()
	}
	
	required init?(coder aDecoder: NSCoder) {
		super.init()
	}
	
	func encodeWithCoder(aCoder: NSCoder) {
	}

	//MARK:- Other
	
	func showScreenForType(type: String, answerType: String?, withPresenter presenter: CIHealthSessionPresenter, interactor:CIHealthSessionInteractor?, navigationController: UINavigationController) {

        var elementViewController: CIHealthSessionBaseViewController?
        
        guard let question = interactor?.getCurrentQuestion() else {
            return
        }


		if type == "TextMedia" {
			
			let textMediaViewController = UIStoryboard(name: "HealthSessionTextMedia", bundle: nil).instantiateInitialViewController() as! HealthSessionTextMediaViewController
			presenter.setupTextMediaViewController(textMediaViewController)
			
			elementViewController = textMediaViewController
		}
		else if let answerType = answerType {
			
			let storyboard = UIStoryboard(name:"CIHealthSessionQuestions", bundle:nil)
			
			switch answerType {
				
			case "OpenEnded":
				elementViewController = storyboard.instantiateViewControllerWithIdentifier("CIHealthSessionOpenQuestionViewController") as! CIHealthSessionOpenQuestionViewController
				
			case "Selection":
                if question.element?.answerSet!.isMultipleChoice == 1 {
                    elementViewController = storyboard.instantiateViewControllerWithIdentifier("HealthSessionMultiChoiceVIewController") as! CIHealthSessionMultiChoiceViewController
                }
                else
                {
                    elementViewController = storyboard.instantiateViewControllerWithIdentifier("CIHealthSessionQuestionViewController") as! CIHealthSessionQuestionViewController
                }
				
			case "Scale":
                let scaleStoryBoard = UIStoryboard(name:"CIHealthSessionScaleQuestion", bundle: nil)
                elementViewController = scaleStoryBoard.instantiateViewControllerWithIdentifier("CIHealthSessionScaleQuestionViewController") as! CIHealthSessionScaleQuestionViewController


            case "Numeric":
             
                let numericStoryboard = UIStoryboard(name:"NumericQuestion", bundle:nil)
                elementViewController = numericStoryboard.instantiateViewControllerWithIdentifier("CINumericOpenQuestionViewController") as! CINumericOpenQuestionViewController

            default:
				
                print("Unsupported protocol question type is encountered: \(answerType)")
				break
			}
			
			elementViewController?.interactor = interactor//this is tmp solution only for Question-type element controllers, see comments inside CIHealthSessionBaseViewController for further details
			
			if let calendarItemId = interactor?.calendarEventOccurrenceId {
				let calendarItem = CIHealthSessionManager.sharedManager.calendarItemForId(calendarItemId)
				elementViewController?.calendarName = calendarItem?.name
			}
		}
		else {
			print("Unsupported protocol element type is encountered: \(type)")
		}
		
		/*
		All details regarding presentation/pushing/other ways of showing controllers MUST be resided on Wireframe layer
		*/
		if let viewController = elementViewController {
			
			showScreen(viewController, withNavigationController: navigationController)
		}
        else
        {
           let identifier = interactor?.protocolElementId
            interactor?.skipProtocol(identifier)
            
            if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true
            {

                interactor?.progressToNextQuestioninDefaultSession()
            }
            else
            {
                interactor?.progressToNextQuestion()
            }
            
        }
	}
	 
	func showScreen(viewController: UIViewController, withNavigationController navigationController: UINavigationController) {
		
		/*
		Use only the first and the current screens - logic of HealthSession doesn't provide anything else. Note that if this behaviour will be changed in the future, we will need to revise the state restoration logic as well (basically, we will need to add it for each and every view controller that can be potentially inside the stack before those which state we are restoring now)
		*/
		let rootViewController = navigationController.viewControllers.first!
		navigationController.setViewControllers([rootViewController, viewController], animated: true)
	}
	
	func presentVideoControllerWithPresentingViewController(presentingViewController: UIViewController, setup: (AVPlayerViewController) -> Void) {
		
		let playerController = AVPlayerViewController()
		setup(playerController)
		
		presentViewController(playerController, withPresentingViewController: presentingViewController)
	}
	
	func presentViewController(viewController: UIViewController, withPresentingViewController presentingViewController: UIViewController) {
		
		presentingViewController.presentViewController(viewController, animated: true, completion: nil)
	}
}
