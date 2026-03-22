//
//  StethRecordingManager.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/8/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit
import AVFoundation

class StethRecordingManager: NSObject {
    
    static let sharedManager = StethRecordingManager()
    
    static let didStopRecordingNotification = "didStopRecordingNotification"
    static let didStopPlayingNotification = "didStopPlayingNotification"
    static let inputAvailableNotification = "inputAvailableNotification"
    let audioFileName :String = "auscultation.m4a"
    let fileFormat = kAudioFormatMPEG4AAC
    

    var recorder :AVAudioRecorder!
    var player :AVAudioPlayer!
    var recordingURL :NSURL!
    var fileName :String!
    
    
    override init() {
       
        super.init()
        
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(didChangeRoute(_:)), name: "AVAudioSessionRouteChangeNotification", object: nil)
        
        
        let newName  = NSUUID().UUIDString + "-" + audioFileName
        self.fileName = newName
        
        let documentsPath = [self.documentPath(), newName]
        self.recordingURL = NSURL.fileURLWithPathComponents(documentsPath)

        //Setup Audio Session
        
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(AVAudioSessionCategoryPlayAndRecord)
            
        }catch let error as NSError{
            
            print("Error: \(error)")
            
        }
        
        var recordingSettings : [String:AnyObject] = [:]
        
        //record as .mp4
        recordingSettings[AVFormatIDKey] = NSNumber(unsignedInt: fileFormat)
        recordingSettings[AVSampleRateKey] = NSNumber(float: 44100.0)
        recordingSettings[AVNumberOfChannelsKey] = NSNumber(int: 2)
        
        
        //init recorder
        
        do {
            try recorder = AVAudioRecorder(URL: recordingURL, settings: recordingSettings)
            recorder?.delegate = self
            recorder?.meteringEnabled = true
            recorder?.prepareToRecord()
            
        }catch let error as NSError{
            
            print("Error: \(error)")
            
        }

    }
    
    func documentPath() -> String {
        return NSSearchPathForDirectoriesInDomains(.DocumentDirectory, .UserDomainMask, true).last!
    }
    
    func filePath() -> String {
        
        return self.documentPath() + "/" + self.fileName
    }
    
    func startRecording() -> Bool{
        
        let started = self.setAudioInput()
        
        if let player = player {
            
            if (player.playing){
                player.stop()
            }
            
        }
        
        if let recorder = recorder{
            if (!recorder.recording) {
                
                let session = AVAudioSession.sharedInstance()
                let _ = try? session.setActive(true)
                
                recorder.record()
                
                
            }
            
        }


        return started
    }
    
    func stopRecording() {
        
        if let recorder = recorder {
            recorder.stop()
            
            let session = AVAudioSession.sharedInstance()
            let _ = try? session.setActive(false)
            
        }
    }
    
    func startPlaying () -> Bool{
        
        if let recorder = recorder {
            
            if !recorder.recording {
                
                player = try? AVAudioPlayer(contentsOfURL: recorder.url)
                player.delegate = self
                player.play()
                
            }
            
            
            
        }
        
        let started = self.setAudioOutput()
        
        return started
        
    }
    
    func stopPlaying() {
        
        if let player = player {
            if player.playing {
                player.stop()
            }
        }
        
    }
    
    func audioFile() -> NSData? {
        
        if let data = NSData(contentsOfURL: recorder.url) {
            
            return data
            
        }
        
        return nil
        
    }
    
    func isStethConnected() -> Bool{
        
        var connected = false
        
        let session = AVAudioSession.sharedInstance()
        
        let inputs = session.availableInputs!
        
        for port in inputs {
            
            if port.portType == AVAudioSessionPortHeadsetMic {
                connected = true
                break
            }
            
        }
        
        return connected
    }
    
    func setAudioInput() -> Bool{
        
        var isSet = true
        
        let session = AVAudioSession.sharedInstance()
        
        if let port = self.getStethPort() {
            do {
                
                try session.setPreferredInput(port)
                
            }catch let error as NSError {
                
                isSet = false
                print("Error setting preferred input: \(error.localizedDescription)")
                
            }
            
            
        }
        
        return isSet
        
        
    }
    
    func setAudioOutput() -> Bool {
        
        var isSet = true
        
        do {
            
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(AVAudioSessionPortOverride.Speaker)

        }catch let error as NSError{
            print("Error changing output: \(error.localizedDescription)")
            isSet = false
        }
    
        return isSet
        
    }
    
    func didChangeRoute(notification :NSNotification){
        
        
        if self.isStethConnected() {
            
            NSNotificationCenter.defaultCenter().postNotificationName(StethRecordingManager.inputAvailableNotification, object: self)
            
        }
        
    }
    
    func getStethPort() -> AVAudioSessionPortDescription? {
        
        let session = AVAudioSession.sharedInstance()
        
        var headsetMicPort :AVAudioSessionPortDescription?
        
        if let inputs = session.availableInputs {

            for port in inputs {
                
                if (port.portType == AVAudioSessionPortHeadsetMic){
                    headsetMicPort = port
                    break
                }
            }
        }
   
        return headsetMicPort
      
    }
    
    func saveToDocuments() ->Bool {
        
        if let player = player {
            
            let filePath = self.filePath()
            
            do {
                
                try player.data?.writeToFile(filePath, options: NSDataWritingOptions.DataWritingAtomic)
            }catch let error as NSError {
                print("Error saving file at path: \(filePath) with error: \(error)")
                return false
            }
            
            
        }
        
        return true
        
    }
    
    
}

extension StethRecordingManager : AVAudioRecorderDelegate
{
 
    func audioRecorderDidFinishRecording(recorder: AVAudioRecorder, successfully flag: Bool) {
        NSNotificationCenter.defaultCenter().postNotificationName(StethRecordingManager.didStopRecordingNotification, object: self)

    }
}

extension StethRecordingManager : AVAudioPlayerDelegate
{
    func audioPlayerDidFinishPlaying(player: AVAudioPlayer, successfully flag: Bool) {
        NSNotificationCenter.defaultCenter().postNotificationName(StethRecordingManager.didStopPlayingNotification, object: self)
    }
}

