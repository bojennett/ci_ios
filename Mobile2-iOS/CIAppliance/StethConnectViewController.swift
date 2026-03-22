//
//  StethConnectViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class StethConnectViewController: UIViewController {
    
    var delegate :StethRecordViewControllerDelegate?
    
    @IBOutlet weak var toolbar : UIToolbar?
    
    var protocolElementID :String?
    
    let recordingManager = StethRecordingManager.sharedManager

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupToolbar()
        
        
        
        
        
    }
    
    override func viewWillAppear(animated: Bool) {
        super.viewWillAppear(animated)
        
        if recordingManager.isStethConnected() {
            
            self.performSegueWithIdentifier("connectedSegue", sender: self)
            
        }else{
            NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(routeChanged(_:)), name: StethRecordingManager.inputAvailableNotification, object: nil)
        }
        
        
    }
    
    func routeChanged(notification :NSNotification) {
        
        if recordingManager.isStethConnected() {
            
            self.performSegueWithIdentifier("connectedSegue", sender: self)
            
        }
        
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    func setupToolbar() {
        
        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        //Convert english to frech using localization ----- Om Bhagwan
        let backBtn = NSLocalizedString("Back", comment: "")
		let cancelButton = PFMBarButtonItem.barButtonWithTitle(String(format:"<< %@",backBtn), target: self, selector: #selector(backButtonPressed(_:)))
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil)
        
        self.toolbar?.items =  [cancelButton, flex]
        
    }
    
    func backButtonPressed(sender:UIButton){
        
        CIHealthSessionPresenter.sharedPresenter.tryCancelMeasurement()
        
        self.dismissViewControllerAnimated(true, completion: nil)
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
        
        if let viewController = segue.destinationViewController as? StethPrepareViewController {
            
            viewController.protocolElementID = self.protocolElementID
            viewController.delegate = self.delegate
            
        }
        
        NSNotificationCenter.defaultCenter().removeObserver(self)
        
    }
    

}
