//
//  StethPrepareViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class StethPrepareViewController: UIViewController {
    
    var delegate :StethRecordViewControllerDelegate?
    
    @IBOutlet weak var toolbar : UIToolbar?
    
    var protocolElementID :String?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupToolbar()

        // Do any additional setup after loading the view.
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
        let backbtn = NSLocalizedString("Back", comment: "")
        let nextbtn = NSLocalizedString("Next", comment: "")
        
        let cancelButton = PFMBarButtonItem.barButtonWithTitle(String(format:"<< %@",backbtn), target: self, selector: #selector(backButtonPressed(_:)))
        let nextButton = PFMBarButtonItem.barButtonWithTitle(String(format:"%@ >>",nextbtn), target: self, selector: #selector(nextButtonPressed(_:)))
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil)
        
        self.toolbar?.items =  [cancelButton, flex, nextButton]
        
    }
    
    func backButtonPressed(sender :UIBarButtonItem){
        
        self.navigationController?.popViewControllerAnimated(true)
        
    }
    
    func nextButtonPressed(sender :UIBarButtonItem){
        
        self.performSegueWithIdentifier("nextScene", sender: nil)
        
    }
    
    
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
        
        if let viewController = segue.destinationViewController as? StethRecordViewController {
            
            viewController.protocolElementID = self.protocolElementID
            viewController.delegate = self.delegate
            
        }
    }


}
