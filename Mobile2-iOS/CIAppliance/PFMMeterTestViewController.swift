//
//  PFMMeterTestViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/13/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import SpirobankSmartKit

class PFMMeterTestViewController: UIViewController, PFMBaseViewController {
    
    @IBOutlet weak var actualContainer :UIView?
    @IBOutlet weak var actualCube :UIView?
    @IBOutlet weak var toolbar :UIToolbar?
    
    //Make outLet for set localize value - Om Bhagwan
    @IBOutlet weak var usingWayLbl: UILabel!
    @IBOutlet weak var usingWayLbl1: UILabel!
    
    
    //Can set patient data before starting tests
    var patient = SOPatient(age: 33, height: 175, weight: 80, ethnic: SOEthnicGroupCaucasian, gender: SOGenderMale)
    
    private let deviceManager = SODeviceManager.sharedManager()
    private var device :SODevice?
    private var testResults :SOResults?
    
    var actualContainerOriginalFrame = CGRect.zero
    var targetContainerOriginalFrame :CGRect?
    var progressOriginalFrame :CGRect?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupToolbar()
        //set title on navigation Bar - Om Bhagwan
     self.navigationItem.title = NSLocalizedString("Peak Flow Test",comment:"")

        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()

        if let connectedDevice = deviceManager.connectedDevice {
            self.device = connectedDevice
            
            deviceManager.addDelegate(self)
            self.device?.addDelegate(self)
            
            patient.difficultyLevel = 100
            
            device?.startTest()
        }
        
         //Frech Langauge Convert - Om Bhagwan
         self.usingWayLbl.text = NSLocalizedString("Blow out as hard as you can.", comment: "")
        self.usingWayLbl1.text =  NSLocalizedString("It is best to do the test standing or seeting upright.", comment: "")
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewDidAppear(animated: Bool) {
        super.viewDidAppear(animated)
        
        if (self.actualContainerOriginalFrame.size.width == 0){
            self.actualContainerOriginalFrame = self.actualContainer!.frame
            self.progressOriginalFrame = self.actualCube?.frame
        }
 
    }
    
    func setupToolbar(){
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        //Frech Langauge Convert - Om Bhagwan
        let backBtn = NSLocalizedString("Back", comment: "")
        let preferredLanguage = NSLocale.preferredLanguages()[0] as String
        var backButton = UIBarButtonItem()

     if preferredLanguage == "en-US" || preferredLanguage == "fr-US" {
            backButton = PFMBarButtonItem.barButtonWithTitle(String(format:"<< %@",backBtn), target: self, selector: #selector(PFMMeterTestViewController.cancelPressed(_:)))
        }
        else
        {
            backButton = PFMBarButtonItem.barButtonWithTitleForOtherButtonSpanish(String(format:"<< %@",backBtn), target: self, selector: #selector(PFMMeterTestViewController.cancelPressed(_:)))
            
        }

        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil)
        
        self.toolbar?.items = [backButton, flex]
        
    }
    
    func measurementFailed(){
        
        deviceManager.disconnect()
        deviceManager.removeDelegate(self)
        
        self.dismissViewControllerAnimated(true, completion: nil)
        
    }
    
    @IBAction func cancelPressed(sender :UIBarButtonItem){
        
        deviceManager.disconnect()
        deviceManager.removeDelegate(self)
        device?.removeDelegate(self)

    
		guard let resultsDelegate = resultsDelegate, let rootViewController = rootViewController else {
			return
		}
    
		resultsDelegate.peakFlowViewControllerDidCancel(rootViewController)
    }
    
    func endTest(results :SOResults){
        
        device?.stopTest()
        testResults = results
        device?.removeDelegate(self)
        deviceManager.removeDelegate(self)
        
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
        
        if segue.identifier == "displayResultsSegue" {
            
            if let viewController = segue.destinationViewController as? PFMResultsViewController {
                
                viewController.results = self.testResults
                
            }
            
        }
        
    }
    
    
    

}

extension PFMMeterTestViewController: SODeviceManagerDelegate
{
    func deviceManager(deviceManager: SODeviceManager!, didUpdateBluetoothWithState state: CBCentralManagerState) {
    
        switch(state){
        
            case .PoweredOn:
        
                print("PFMTestViewController: Bluetooth is on...")
        
                break
        
            default:
        
                print("PFMTestViewController: Bluetooth status is \(state)")
                
                break
        }
    
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDiscoverDeviceWithInfo deviceInfo: SODeviceInfo!) {
    
        print("PFMTestViewController: didDiscoverDeviceWithInfo \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")
    
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didConnectDevice device: SODevice!) {
    
        print("PFMSTestViewController: didConnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")
    
    }
    
    func firmareNotSupported() {
    
        //TODO: Alert
        self.measurementFailed()
    
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDisconnectDevice device: SODevice!) {
        if( device != nil ){
            print("PFMTestViewController: didDisconnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")
        }
        
        self.measurementFailed()
    
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didFailToConnectDeviceWithInfo deviceInfo: SODeviceInfo!) {
        if( deviceInfo != nil ){
            print("PFMTestViewController: didFailToConnectDeviceWith \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")
        }
        self.measurementFailed()
    
    }
    
}


extension PFMMeterTestViewController: SODeviceDelegate
{
    
    func soDevice(soDevice: SODevice!, didUpdateFlowValue value: Float, isFirstPackage: Bool) {
        
        var actual = self.patient.actualPercentageOfTargetWithFlow(value, volumeStep: self.device!.volumeStep, isFirstPackage: isFirstPackage) as Float
        
        if(actual > 100){
            actual = 100
        }
        
        let maxActualPts = self.actualContainerOriginalFrame.size.height
        let actualPtsFromPercentage = (CGFloat(actual) / 100) * maxActualPts
        var newActualFrame = self.actualCube?.frame
        
        if((actualPtsFromPercentage + 5) - newActualFrame!.size.height > 10){
            
            newActualFrame?.size.height = actualPtsFromPercentage + 5
            newActualFrame?.origin.y = self.progressOriginalFrame!.origin.y - actualPtsFromPercentage
            
            UIView.animateWithDuration(0.15, animations: { () -> Void in
                self.actualCube?.frame = newActualFrame!
            })
            
        }
        
    }
    
    func soDevice(soDevice: SODevice!, didUPdateResults results: SOResults!) {
        
        self.endTest(results)
        
        self.performSegueWithIdentifier("displayResultsSegue", sender: self)
        
    }
    
    func soDeviceDidStopTest(soDevice: SODevice!) {
        
    }
    
    func soDevice(soDevice: SODevice!, didUpdateLastCommandStatus isSucceded: Bool) {
        
    }
    
    func soDeviceDidRestartTest(soDevice: SODevice!) {
        
    }
    
}