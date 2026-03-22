//
//  PFMPrepareViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/18/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import SpirobankSmartKit

class PFMPrepareViewController: UIViewController, PFMBaseViewController {
    
    
    @IBOutlet weak var containerView :UIView?
    @IBOutlet weak var toolbar :UIToolbar?
    
    //Make outlet for set localize value - Om Bhagwan
    @IBOutlet weak var describeLbl: UILabel!
    @IBOutlet weak var warningLbl: UILabel!

    let deviceManager = SODeviceManager.sharedManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupToolbar()

        //Frech Langauge Convert - Om Bhagwan
        self.navigationItem.title = NSLocalizedString("Peak Flow Test",comment:"")
        
        // Do any additional setup after loading the view.
        deviceManager.initBluetooth()
        
        self.deviceManager.addDelegate(self)

        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()
        
        
        //Frech Langauge Convert - Om Bhagwan
        self.describeLbl.text = NSLocalizedString("Insert the mouthpiece in your mouth beyond your teeth, and close your lips tightly over it so that the air you breath has to pass only through the mouthpiece.",comment:"")
        
        //Frech Langauge Convert - Om Bhagwan
        self.warningLbl.text = NSLocalizedString("The mouthpiece must be properly located behind the teeth as shown.",comment:"")

    }
    
    override func viewDidAppear(animated: Bool) {
        super.viewDidAppear(animated)

        if deviceManager.connectedDevice == nil {

            self.performSegueWithIdentifier("ConnectDevice", sender: self)
        }

    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
    func setupToolbar(){
        
        self.navigationItem.setHidesBackButton(true, animated: false);
        
        //Frech Langauge Convert - Om Bhagwan
        let backBtn = NSLocalizedString("Back", comment: "")
        let nextBtn = NSLocalizedString("Next", comment: "")
        
        var cancelBtn = UIBarButtonItem()
        var nextButton = UIBarButtonItem()
        
         let preferredLanguage = NSLocale.preferredLanguages()[0] as String
        

        if preferredLanguage == "en-US" || preferredLanguage == "fr-US" {
            cancelBtn = PFMBarButtonItem.barButtonWithTitle(String(format: "<< %@",backBtn), target: self, selector: #selector(PFMPrepareViewController.cancelPressed(_:)))
            nextButton = PFMBarButtonItem.barButtonWithTitle(String(format:"%@ >",nextBtn), target: self, selector: #selector(PFMPrepareViewController.nextPressed(_:)))
        }
                else
                  {
                    cancelBtn = PFMBarButtonItem.barButtonWithTitleForOtherButtonSpanish(String(format: "<< %@",backBtn), target: self, selector: #selector(PFMPrepareViewController.cancelPressed(_:)))
                    nextButton = PFMBarButtonItem.barButtonWithTitleForOtherButtonSpanish(String(format:"%@ >",nextBtn), target: self, selector: #selector(PFMPrepareViewController.nextPressed(_:)))
                    
                    }
             

        
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil);
        
        self.toolbar?.items = [cancelBtn, flex, nextButton];

      
        
    }

    @IBAction func nextPressed(sender :UIButton) {
        
        self.deviceManager.removeDelegate(self)
        
        self.performSegueWithIdentifier("startTestSegue", sender: nil)
        
    }
    
    @IBAction func cancelPressed(sender :UIButton) {
		
		guard let resultsDelegate = resultsDelegate, let rootViewController = rootViewController else {
			return
		}
		
		resultsDelegate.peakFlowViewControllerDidCancel(rootViewController)
    }

}
extension PFMPrepareViewController: SODeviceManagerDelegate
{
    func deviceManager(deviceManager: SODeviceManager!, didUpdateBluetoothWithState state: CBCentralManagerState) {
        
        switch(state){
            
        case .PoweredOn:
            
            print("PFMSearchViewController: Bluetooth is on...")
            
            break
            
        default:
            
            print("PFMSearchViewController: Bluetooth status is \(state)")
            
            break
            
        }
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDiscoverDeviceWithInfo deviceInfo: SODeviceInfo!) {
        
        print("PFMSearchViewController: didDiscoverDeviceWithInfo \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didConnectDevice device: SODevice!) {
        
        print("PFMSearchViewController: didConnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")
    
    }
    
    func firmareNotSupported() {
        
        //TODO: Alert
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDisconnectDevice device: SODevice!) {
        
        print("PFMSearchViewController: didDisconnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")

    }
    
    func deviceManager(deviceManager: SODeviceManager!, didFailToConnectDeviceWithInfo deviceInfo: SODeviceInfo!) {
        
        print("PFMSearchViewController: didFailToConnectDeviceWith \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")

    }
}
