//
//  HealthSessionMeasurementChoiceViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 1/31/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


protocol HealthSessionMeasurementChoiceViewControllerDelegate : NSObjectProtocol {
	
	func choiceViewController(controller: HealthSessionMeasurementChoiceViewController, didSelectInputType measurementCollectType: CIVitalOptionsType)
}


class HealthSessionMeasurementChoiceViewController: CIHealthSessionBaseViewController {
    @IBOutlet weak var aboutGuideLbl: UILabel!

	@IBOutlet private weak var manualButton: UIButton!
    
    @IBOutlet weak var useDevice: CIButton!
    
    @IBOutlet weak var headerview: CIMainHeaderView!
    
  
   
    override func viewDidLoad() {
    
        self.aboutGuideLbl.text = NSLocalizedString("How do you wish to take your measurement?", comment: "")
         self.manualButton.setTitle(NSLocalizedString("Enter Manually", comment: ""), forState: UIControlState.Normal)
         self.useDevice.setTitle(NSLocalizedString("Use Device", comment: ""), forState: UIControlState.Normal)
          headerview.delegate = self
    }
}
//MARK:- Presenter communication

private extension HealthSessionMeasurementChoiceViewController {

	@IBAction private func onChooseInputType(button: UIButton) {

		let type = button == manualButton ? CIVitalOptionsManual : CIVitalOptionsWireless
		
		let delegate = presenter as! HealthSessionMeasurementChoiceViewControllerDelegate
		delegate.choiceViewController(self, didSelectInputType: type)
	}
}
