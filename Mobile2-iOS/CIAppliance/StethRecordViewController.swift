//
//  StethRecordViewController.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit


protocol StethRecordViewControllerDelegate {
    
    func stethRecordViewController(viewController: StethRecordViewController, finishedRecordingAtPath path:String, forProtocolElementID:String, fileName: String)
}
class StethRecordViewController: UIViewController {
    
    
    
    var protocolElementID :String?
    
    @IBOutlet weak var toolbar :UIToolbar?
    @IBOutlet weak var statusLabel :UILabel?
    @IBOutlet weak var countdownLabel :UILabel?
    @IBOutlet weak var recordButton :UIButton?
    @IBOutlet weak var playButton :UIButton?
    
    var doneButton :UIBarButtonItem?
    
    @IBOutlet weak var recordingProgress :UIProgressView?
    
    var delegate :StethRecordViewControllerDelegate?
    
    var playing = false
    var recording = false
    var recordingPath :NSURL?
    var assetID :String?
    var countdownTime : Int = 3
    
    let recordingManager = StethRecordingManager.sharedManager
    

    override func viewDidLoad() {
        super.viewDidLoad()

        playing = false
        recording = false
        
        self.setupToolbar(false)
        
        recordButton?.enabled = false

        playButton?.enabled = false
        
        self.recordingProgress?.hidden = true
        
        self.countdownTime = 3
        
        NSTimer.scheduledTimerWithTimeInterval(1.0, target: self, selector: #selector(countdownTimerFired(_:)), userInfo: nil, repeats: true)
        
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(didStopPlaying(_:)), name: StethRecordingManager.didStopPlayingNotification, object: nil)
        
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(didStopRecording(_:)), name: StethRecordingManager.didStopRecordingNotification, object: nil)
        
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    func setupToolbar(showDone :Bool){
        
        self.toolbar?.barTintColor = UIColor(red:0.26, green:0.71, blue:0.91, alpha:1.0)
        self.toolbar?.tintColor = UIColor.whiteColor()
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        //Convert english to frech using localization ----- Om Bhagwan
        let backbtn = NSLocalizedString("Back", comment: "")
        let doneBtn = NSLocalizedString("Done", comment: "")
        
        let cancelButton = PFMBarButtonItem.barButtonWithTitle(String(format:"<< %@",backbtn), target: self, selector: #selector(backButtonPressed(_:)))
        doneButton = PFMBarButtonItem.barButtonWithTitle(String(format:"%@",doneBtn), target: self, selector: #selector(doneButtonPressed(_:)))
        
        let flex = UIBarButtonItem(barButtonSystemItem: .FlexibleSpace, target: nil, action: nil)
        
        if (showDone){
            self.toolbar?.items =  [cancelButton, flex, doneButton!]
        }else{
            self.toolbar?.items =  [cancelButton, flex]
        }
        
    }
    
    func didStopPlaying(notification :NSNotification) {
        
        recordButton?.enabled = true
        playButton?.setTitle(NSLocalizedString("Play", comment: ""), forState: .Normal)
        self.playing = false
        
    }
    
    func didStopRecording(notification :NSNotification) {
        
        self.recordingPath = recordingManager.recordingURL
        
        self.setupToolbar(true)
        
    }
    
    func countdownTimerFired(timer :NSTimer){
        
        self.countdownTime -= 1
		
        
        if (self.countdownTime == 0){
            
            timer.invalidate()
            self.countdownLabel?.hidden = true
            self.recordingProgress?.hidden = false
            self.statusLabel?.text = NSLocalizedString("Recording...", comment: "")
            self.countdownTime = 0
            NSTimer.scheduledTimerWithTimeInterval(0.25, target: self, selector: #selector(progressTimerFired(_:)), userInfo: nil, repeats: true)
            
            self.recordTapped(self)
            
        }
        
        self.countdownLabel?.text = "\(self.countdownTime)"
        
        
        
    }
    
    func progressTimerFired(timer :NSTimer){
        
        if (self.countdownTime == 100){
            
            timer.invalidate()
            self.statusLabel?.text = NSLocalizedString("Recording finished! Press Done, or Back to try again.", comment: "")
            self.setupToolbar(true)
            self.recordTapped(self)
        }else{
            
            self.countdownTime += 1
            recordingProgress?.setProgress(Float(self.countdownTime)/100.0, animated: true)
            
        }
        
    }
    
    @IBAction func playTapped (sender: AnyObject) {
        
        if (playing){
            
            recordButton?.enabled = true
            playButton?.setTitle(NSLocalizedString("Play", comment: ""), forState: .Normal)
            recordingManager.stopPlaying()
            playing = false
            
        }else{
            
            recordingManager.stopRecording()
            recordButton?.enabled = true
            recordingManager.startPlaying()
            playButton?.setTitle(NSLocalizedString("Stop", comment: ""), forState: .Normal)
            playing = true
            
        }
        
        
    }
    
    @IBAction func recordTapped (sender :AnyObject){
        
        if (recording){
            
            playButton?.enabled = true
            recordingManager.stopRecording()
            recordButton?.setTitle(NSLocalizedString("Record", comment: ""), forState: .Normal)
            recording = false
            
        }else{
            
            playButton?.enabled = false
            recordingManager.startRecording()
            recordButton?.setTitle(NSLocalizedString("Stop", comment: ""), forState: .Normal)
            recording = true
            
        }
        
    }
    
    func doneButtonPressed(sender :UIBarButtonItem) {
        
        self.saveRecordingAndUpload()
    }
    
    func backButtonPressed(sender :UIBarButtonItem){
        
        self.navigationController?.popViewControllerAnimated(true)
    }

    
    func saveRecordingAndUpload(){
        
        recordingManager.saveToDocuments()
        
        let fileName = recordingManager.fileName
        
        if let delegate = self.delegate,
        let questionID = self.protocolElementID{
            
            delegate.stethRecordViewController(self, finishedRecordingAtPath: recordingManager.filePath(), forProtocolElementID: questionID, fileName: fileName)
        }
  
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */

}
