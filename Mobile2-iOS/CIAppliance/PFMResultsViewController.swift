//
//  PFMResultsViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/18/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import SpirobankSmartKit

class PFMResultsViewController: UIViewController, PFMBaseViewController {
    
    @IBOutlet weak var pefLabel :UILabel?
    @IBOutlet weak var fvcLabel :UILabel?
    @IBOutlet weak var fev1Label :UILabel?
    @IBOutlet weak var ratioLabel :UILabel?
    
    @IBOutlet weak var toolbar :UIToolbar?
    
    @IBOutlet weak var resultsMessageLabel :UILabel?
    @IBOutlet weak var doneButton :UIBarButtonItem?
    
    
    ////Make outlet of label to set value of localization - Om Bhagwan
    @IBOutlet weak var peakExpiratoryFlowLbl: UILabel!
    @IBOutlet weak var forcedVitalCapacityLbl: UILabel!
    @IBOutlet weak var ForcedExpiratoryVolumeLbl: UILabel!
    @IBOutlet weak var ratiobLbl: UILabel!
    

    let deviceManager = SODeviceManager.sharedManager()
    var device :SODevice?
    var patient :SOPatient?
    var results :SOResults?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 7/15/16 WCJ - remove Done button on incomplete result
        // moved to end of method
//        self.setupToolbar()
//        
//        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
//        self.toolbar?.tintColor = UIColor.whiteColor()
        
        //set title in localization - Om Bhagwan
        self.navigationItem.title = NSLocalizedString("Peak Flow Test",comment:"")
        
        if let connectedDevice = deviceManager.connectedDevice {
            
            self.device = connectedDevice
            self.patient = SOPatient.sharedPatient()
            
        }else{
            
            print("ResultsViewController: No device connected...")
            
        }
        
        if let message = self.patient?.qualityMessageForResults(self.results) {
            
            if(self.isTestSuccess(message)){
                
                self.displayResults()
                self.doneButton?.enabled = true
                self.setupToolbar()
                
            }else{
                
                self.resultsMessageLabel?.text = self.getResultsStringForQualityMessage(message)
                
                self.doneButton?.enabled = false
               // self.doneButton?.en = true
                self.altSetupToolbar()
                
            }

        }

       self.resultsMessageLabel?.text = NSLocalizedString("Your Results", comment:"")
        
        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()

        setStringValueForFrenchLangauge()
    }

    // 7/15/16 WCJ - No Done button if incomplete result
    func altSetupToolbar(){
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        let retryBtn = NSLocalizedString("Retry", comment: "")
       var cancelButton = UIBarButtonItem()
        let preferredLanguage = NSLocale.preferredLanguages()[0] as String
 if preferredLanguage == "en-US" {
             cancelButton = PFMBarButtonItem.barButtonWithTitle(String(format:"%@ >",retryBtn), target: self, selector: #selector(retryButtonPressed(_:)))
        }
        else if preferredLanguage == "fr-US"
        {
           cancelButton = PFMBarButtonItem.barButtonWithTitleForRetryButton(String(format:"%@ >",retryBtn), target: self, selector: #selector(retryButtonPressed(_:)))
        }
else
{
    cancelButton = PFMBarButtonItem.barButtonWithTitleForRetryButtonSpanish(String(format:"%@ >",retryBtn), target: self, selector: #selector(retryButtonPressed(_:)))
        
}

        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil)
        
        self.toolbar?.items = [cancelButton, flex]
    }

   func setupToolbar(){
        
        self.navigationItem.setHidesBackButton(true, animated: false);
        
         //Frech Langauge Convert - Om Bhagwan
        let retryBtn = NSLocalizedString("Retry",comment:"")
        let doneBtn = NSLocalizedString("Done",comment:"")
        
     var cancelButton = UIBarButtonItem()

         //Condition Check if english langauge then button size decerse othewise button size increase - Om Bhagwan
      let preferredLanguage = NSLocale.preferredLanguages()[0] as String
        if preferredLanguage == "en-US" {
             cancelButton = PFMBarButtonItem.barButtonWithTitle(String(format:"<< %@",retryBtn), target: self, selector: #selector(PFMResultsViewController.retryButtonPressed(_:)))
        }
        else if preferredLanguage == "fr-US"
        {
            cancelButton = PFMBarButtonItem.barButtonWithTitleForRetryButton(String(format:"<< %@",retryBtn), target: self, selector: #selector(PFMResultsViewController.retryButtonPressed(_:)))
        }
else
{
     cancelButton = PFMBarButtonItem.barButtonWithTitleForRetryButtonSpanish(String(format:"<< %@",retryBtn), target: self, selector: #selector(PFMResultsViewController.retryButtonPressed(_:)))
}

        let nextButton = PFMBarButtonItem.barButtonWithTitle(String(format:"%@",doneBtn), target: self, selector: #selector(PFMResultsViewController.doneButtonPressed(_:)))
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil);
        
        self.toolbar?.items = [cancelButton, flex, nextButton];
        
    }

    //Frech Langauge Convert - Om Bhagwan
    func setStringValueForFrenchLangauge()
    {
        self.peakExpiratoryFlowLbl.text = NSLocalizedString("Peak Expiratory Flow (PEF)", comment: "")
        self.forcedVitalCapacityLbl.text = NSLocalizedString("Forced Vital Capacity (FVC)", comment: "")
        self.ForcedExpiratoryVolumeLbl.text = NSLocalizedString("Forced Expiratory Volume (FEV1)", comment: "")
        self.ratiobLbl.text = NSLocalizedString("FEV1/FVC Ratio", comment: "")
        
    }

    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func doneButtonPressed(sender :UIBarButtonItem){
    
        saveResults()
        }
        
    @IBAction func retryButtonPressed(sender :UIBarButtonItem){
    
        guard let rootViewController = rootViewController else {
			return
    }
    
        let prepareViewController = rootViewController.viewControllers[1]
        rootViewController.popToViewController(prepareViewController, animated: true)
        
        
    }
    
    private func pefValue()-> Int{
        
        return Int((Float(self.results!.pef_cLs) / 100.0) * 60.0)
        
    }
    
    private func fvcValue()-> Float{
        
        return (Float(self.results!.fvc_cL) / 100.0)
        
    }
    
    private func fevValue()-> Float{
        
        return (Float(self.results!.fev1_cL) / 100.0)
        
    }
    
    private func fev1FVCRatioValue() -> Float {
        
        return NSString(format: "%.2f", self.results!.fev1_fvc_pcnt).floatValue
        
    }
    
    func displayResults() {
        
        let pef = self.pefValue()
        let fvc = self.fvcValue()
        let fev = fevValue()
        let fev1_fvc = fev1FVCRatioValue()
        
    
        self.pefLabel?.text = NSString(format: " %i L/m", pef) as String
        self.fvcLabel?.text = NSString(format: " %.2f L", fvc) as String
        self.fev1Label?.text = NSString(format: " %.2f L", fev) as String
        self.ratioLabel?.text = NSString(format: " %.2f %%", fev1_fvc) as String

    }
    
    func saveResults() {
            
		guard let resultsDelegate = resultsDelegate, let rootViewController = rootViewController else {
			return
        }

		resultsDelegate.peakFlowViewController(rootViewController, didCaptureResultWithPef: pefValue(), fev: fevValue(), fvc: fvcValue(), ratio: fev1FVCRatioValue(), onDate: NSDate())
    }
    
    func isTestSuccess(message :SOQualityMessage) -> Bool{
        
        var success = false
        
        if(message == SOQualityMessageGoodSession ||
            message == SOQualityMessageGoodBlow){
                
                success = true
        }
        
        return success
    }
    
    func getResultsStringForQualityMessage(message :SOQualityMessage) -> String {
        
        var string = ""
        
        switch(message){
        case SOQualityMessageAvoidCoughing:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageAvoidCoughing")
            string = "Try again - Avoid coughing."
            break
        case SOQualityMessageBlowOutFaster:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageBlowOutFaster")
            string = "Try again - Blow out faster."
            break
        case SOQualityMessageDontEsitate:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageDontEsitate")
            string = "Try again - Don't hesitate."
            break
        case SOQualityMessageDontStartTooEarly:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageDontStartTooEarly")
            string = "Try again - Don't start too early."
            break
        case SOQualityMessageBlowOutLonger:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageBlowOutLonger")
            string = "Try again - Blow Out Longer."
            break
        case SOQualityMessageAbruptEnd:
            print("TestViewController QUALITY MESSAGE: SOQualityMessageAbruptEnd")
            string = "Try again - Abrupt End."
            break
        default:
            print("TestViewController QUALITY MESSAGE: Default")
            string = "Try again."
            break
        }
        
        return string
        
    }




}
