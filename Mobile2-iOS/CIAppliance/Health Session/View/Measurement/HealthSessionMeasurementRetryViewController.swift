//
//  HealthSessionMeasurementRetryViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/3/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


protocol HealthSessionMeasurementRetryViewControllerDelegate : NSObjectProtocol {

	func retryViewController(controller: HealthSessionMeasurementRetryViewController, didFinishWithResult retry: Bool)
}

class HealthSessionMeasurementRetryViewController: CIHealthSessionBaseViewController {

		
	@IBOutlet private weak var retryLabel: UILabel!
	@IBOutlet private weak var retryButton: UIButton!
    @IBOutlet weak var cancelButton: CIButton!
    var cancelledMeasurement:CIMeasurement!

    
    var measurementType: CIMeasurementType? {
        
        didSet {
            refreshRetryLabel()
        }
    }
    
    var assessmentTypeText: String? {
        
        didSet {
            refreshRetryLabel()
        }
    }
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
            refreshRetryLabel()
        
       // self.retryLabel.text = "Hello"
    }
    
    private func refreshRetryLabel() {
        
        guard isViewLoaded() else {
            return
        }
        
        var displayingText: String?
        
        if let assessmentTypeText = assessmentTypeText {
            displayingText = assessmentTypeText
        }
        else if let type = measurementType {
            displayingText = self.dynamicType.measurementNameForType(type)
        }
        
        if let displayingText = displayingText {
            if displayingText == "Spirometer"  {
                 self.retryLabel.text = NSLocalizedString("No Spirometer Reading was recorded. Would you like to try taking your Spirometer Measurement again?", comment: "")
            }
            else if displayingText == "Blood Pressure"
            {
                self.retryLabel.text = NSLocalizedString("No Blood Pressure Reading was recorded. Would you like to try taking your Blood Pressure Measurement again?", comment: "")
            }
            else if displayingText == "Blood Sugar"
            {
                self.retryLabel.text = NSLocalizedString("No Blood Sugar Reading was recorded. Would you like to try taking your Blood Sugar Measurement again?", comment: "")
            }
            else if displayingText == "Oxygen %"
            {
                self.retryLabel.text = NSLocalizedString("No Oxygen % Reading was recorded. Would you like to try taking your Oxygen % Measurement again?", comment: "")
            }
            else if displayingText == "Temprature"
            {
                self.retryLabel.text = NSLocalizedString("No Temprature Reading was recorded. Would you like to try taking your Temprature Measurement again?", comment: "")
            }
            else if displayingText == "Weight"
            {
                self.retryLabel.text = NSLocalizedString("No Weight Reading was recorded. Would you like to try taking your Weight Measurement again?", comment: "")
            }
            else if displayingText == "Pedometer"
            {
                self.retryLabel.text = NSLocalizedString("No Pedometer Reading was recorded. Would you like to try taking your Pedometer Measurement again?", comment: "")
            }
            self.retryButton.setTitle(NSLocalizedString("Retry", comment: ""), forState: UIControlState.Normal)
                self.cancelButton.setTitle(NSLocalizedString("Cancel", comment: ""), forState: UIControlState.Normal)
                print(displayingText)
         
        
        }
       
    }
    
    private class func measurementNameForType(type: CIMeasurementType) -> String {
        
        var name: String!
        
        switch type {
            
        case CIMeasurementTypeQuestion:
            name = "Question"
        case CIMeasurementTypeBloodSugar:
            name = "Blood Sugar"
        case CIMeasurementTypeBloodPressure:
            name = "Blood Pressure"
        case CIMeasurementTypeWeight:
            name = "Weight"
        case CIMeasurementTypeOxygen:
            name = "Oxygen %"
        case CIMeasurementTypePeakFlow:
            name = "Spirometer"
        case CIMeasurementTypePedometer:
            name = "Steps"
        case CIMeasurementTypeTemperature:
            name = "Temperature"
        default:
            assertionFailure("Unknown measurement type")
            name = "UNKNOWN"
        }
        
        return name
    }
    
    @IBAction func cancelBtn(sender: AnyObject) {
        
        /*
         Persist the measurement
         */
        
        CIHealthSessionInteractor.sharedInteractor.CancelledMeasurement = "true"
        
        CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(cancelledMeasurement, withNilNext:true)

        self.navigationController?.popViewControllerAnimated(true)
        
        CIHealthSessionPresenter.sharedPresenter.resetRetryCounter()
        
    }

   
}

//MARK:- Presenter communication

private extension HealthSessionMeasurementRetryViewController {
	
	@IBAction private func onRetry(button: UIButton) {
		
		let retry = button == retryButton
		
		let delegate = presenter as! HealthSessionMeasurementRetryViewControllerDelegate
		delegate.retryViewController(self, didFinishWithResult: retry)
	}
}




//MARK:- State Restoration

extension HealthSessionMeasurementRetryViewController {
	
	override func encodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.encodeRestorableStateWithCoder(coder)
		
		if let measurementType = measurementType {
			coder.encodeObject(NSNumber(int: measurementType.rawValue), forKey:"measurementType")
		}

		coder.encodeObject(assessmentTypeText, forKey: "assessmentTypeText")
	}
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.decodeRestorableStateWithCoder(coder)
		
		/*
		Both presenter and interactor are restored at this moment
		*/
		if let measurementTypeNumber = coder.decodeObjectForKey("measurementType") as? NSNumber {
			
			measurementType = CIMeasurementType(rawValue: measurementTypeNumber.intValue)
		}
		else {
			measurementType = nil
		}
		
		assessmentTypeText = coder.decodeObjectForKey("assessmentTypeText") as? String
	}
}
