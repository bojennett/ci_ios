//
//  PFMSearchViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 1/12/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import SpirobankSmartKit

class PFMSearchViewController: UIViewController, PFMBaseViewController {
    
    //Frech Langauge Convert - Om Bhagwan
    private let searchDescText = NSLocalizedString("Searching for Compatible Device", comment: "")
    private let connectDescText = NSLocalizedString("Device found, attempting to connect", comment: "")
    private let connectedDescText = NSLocalizedString("Device Connected", comment: "")
    private let foundDeviceText = NSLocalizedString("Device Connected", comment: "")
    private let searchingText = NSLocalizedString("Searching...", comment: "")
    private let connectingText = NSLocalizedString("Connecting...", comment: "")
    private let connectedText = NSLocalizedString("Connected", comment: "")
    
    @IBOutlet weak var topStatusLabel :UILabel?
    
    @IBOutlet weak var toolbar :UIToolbar?
    @IBOutlet weak var imageView :UIImageView?


    var isScanning = false
    var isSetup = false
    
    var meterDevice :SODevice?
    
    var deviceManager = SODeviceManager.sharedManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupToolbar()
        
        deviceManager.initBluetooth()
        
        //Frech Langauge Convert - Om Bhagwan
        self.navigationItem.title = NSLocalizedString("Peak Flow Test",comment:"")
        
        
        //Add the delegate for SpirobankSmartKit
        deviceManager.addDelegate(self)
        
        
        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()
        
        if(deviceManager.bluetoothState() == .PoweredOn){
            
            self.isSetup = true
            self.beginDeviceSearch()
            
        }else{
            
            self.isSetup = false
            self.isScanning = false
            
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
        let preferredLanguage = NSLocale.preferredLanguages()[0] as String
        var backButton = UIBarButtonItem()
        if preferredLanguage == "en-US" || preferredLanguage == "fr-US" {
             backButton = PFMBarButtonItem.barButtonWithTitle(String(format: "<< %@",backBtn), target: self, selector: #selector(PFMSearchViewController.backButtonPressed(_:)))
}
        else
          {
         backButton = PFMBarButtonItem.barButtonWithTitleForOtherButtonSpanish(String(format: "<< %@",backBtn), target: self, selector: #selector(PFMSearchViewController.backButtonPressed(_:)))
            
            }
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil);
        self.toolbar?.items = [backButton, flex];
    
        
    }
    func beginDeviceSearch(){
        
        self.topStatusLabel?.text = searchDescText
        
        deviceManager.startDiscovery()
        
        self.isScanning = true
        
    }
    
    func connectionFailed(){
        
        deviceManager.stopDiscovery()
        deviceManager.disconnect()
        self.isScanning = false
        
        //TODO: Create Warning Alert
        
        self.beginDeviceSearch()
        
    }
    
    @IBAction func backButtonPressed(sender :UIBarButtonItem){
        
		guard let resultsDelegate = resultsDelegate, let rootViewController = rootViewController else {
			return
		}
        
		resultsDelegate.peakFlowViewControllerDidCancel(rootViewController)
    }

}

extension PFMSearchViewController: SODeviceManagerDelegate
{
    func deviceManager(deviceManager: SODeviceManager!, didUpdateBluetoothWithState state: CBCentralManagerState) {
        
        switch(state){
            
        case .PoweredOn:
            
            print("PFMSearchViewController: Bluetooth is on...")
            
            self.isSetup = true
            
            if self.isScanning == false {
                self.beginDeviceSearch()
            }
            
            break
        default:
            
            print("PFMSearchViewController: Bluetooth status is \(state)")
            
            if self.isScanning == true {
                deviceManager.stopDiscovery() //Already Scanning, stop.
            }
            
            self.isScanning = false
            
            break

        }
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDiscoverDeviceWithInfo deviceInfo: SODeviceInfo!) {
        
        print("PFMSearchViewController: didDiscoverDeviceWithInfo \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")
        
        self.topStatusLabel?.text = connectDescText
        //self.bottomButton?.setTitle(connectingText, forState: .Normal)
        
        deviceManager.connect(deviceInfo.deviceID)
        
        
        
    }
    
    func nextScene(){
         self.performSegueWithIdentifier("deviceConnectedSegue", sender: self)
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didConnectDevice device: SODevice!) {
        
        print("PFMSearchViewController: didConnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")

        self.topStatusLabel?.text = connectedDescText
        
        self.meterDevice = device
        
        let image = UIImage(named: "MIR_SmartOne")
        
        self.imageView?.image = image
        
        self.performSelector(#selector(nextScene), withObject: nil, afterDelay: 3.0)

    
    }
    
    func firmareNotSupported() {
        
        //TODO: Alert
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didDisconnectDevice device: SODevice!) {
        
        print("PFMSearchViewController: didDisconnectDevice \(device.deviceInfo.name) with serial number \(device.deviceInfo.serialNumber)")
        
        self.connectionFailed()
        
    }
    
    func deviceManager(deviceManager: SODeviceManager!, didFailToConnectDeviceWithInfo deviceInfo: SODeviceInfo!) {
        
        print("PFMSearchViewController: didFailToConnectDeviceWith \(deviceInfo.name) with serial number \(deviceInfo.serialNumber)")
        
        self.connectionFailed()
        
    }
}