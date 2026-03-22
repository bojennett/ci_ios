//
//  CIHealthSessionPresenter.swift
//  CIAppliance
//
//  Created by Joshua Ryan on 1/19/16.
//  Copyright © 2016 Productive Edge, LLC. All rights reserved.
//

import Foundation

import AVKit
import AVFoundation


@objc
class CIHealthSessionPresenter : NSObject, CIHealthSessionWireframeHandling {
    
    var defaultHealtSession = NSString()
    
    var cancelledMeasurement = CIManualMeasurement()

    static let sharedPresenter: CIHealthSessionPresenter = {
        
        let sharedPresenter = CIHealthSessionPresenter()
        return sharedPresenter
    }()
    
    class func encodeWithCoder(coder: NSCoder) {
        
        /*
         Encode the presenter's state. There is no reason to encode the presenter itself, because it's implemented as shared singleton (so we won't be able to decode and set it up later anyway)
         */
        coder.encodeObject(sharedPresenter.healthSessionWireframe, forKey: "sharedPresenter.healthSessionWireframe")
    }
    
    class func decodeWithCoder(coder: NSCoder) {
        
        /*
         Decode the (shared) presenter's state. REDO this. The presenter should not be implemented as a singleton
         */
        sharedPresenter.healthSessionWireframe = coder.decodeObjectForKey("sharedPresenter.healthSessionWireframe") as? CIHealthSessionWireframe
    }
    
    private override init() {
        
        super.init()
        NSNotificationCenter.defaultCenter().addObserver(self, selector: #selector(onExternalMeasurementDataReceived(_:)), name: NOTIFICATION_HS_APP_DATA_RECEIVED, object: nil)
    }
    
    deinit {
        NSNotificationCenter.defaultCenter().removeObserver(self)
    }

    func progressToStethescope(element:CIProtocolElement){
		
		// TODO: VC creation shouldn't live here, needs to be in the wireframe
        let storyboard = UIStoryboard(name: "StethStoryBoard", bundle: nil);
        
        if let navController = storyboard.instantiateInitialViewController() as? UINavigationController,
            let stethVC = navController.visibleViewController as? StethConnectViewController {
            
            stethVC.delegate = CIHealthSessionInteractor.sharedInteractor;
            stethVC.protocolElementID = element.identifier;
            healthSessionWireframe?.showScreen(stethVC, withNavigationController: rootNavigationController)
        }
    }
    
    func progressToQuestion(question: CIProtocolElement!) {
        
        // Must be on main thread...
        assert(NSThread.isMainThread(), "question progression must be executed on main thread...")
        
        if let question = question {
            
            let element = question.element
            let type = element!.type
            
            if type == "Measurement" {
                /*
                 Measurement elements require relatively complicated hierarchy of view controllers and external iHealth application transitions
                 */
                CIHealthSessionInteractor.sharedInteractor.progressToMeasurementElement(question, withCollectType: nil)
                
            } else if type == "Assessment" {
                
                CIHealthSessionInteractor.sharedInteractor.progressToAssesmentElement(question);
                
            } else {
                
                let answerType = question.element!.answerSet?.type
                
                /*
                 The element is not a measurement. It can be of Text&Media type, one of Question types, or something that we still don't support
                 */
                
                healthSessionWireframe?.showScreenForType(type!,
                                                          answerType: answerType,
                                                          withPresenter: self,
                                                          interactor: CIHealthSessionInteractor.sharedInteractor,
                                                          navigationController: rootNavigationController)
            }
        }
    }

	func MakeHealthSessionDefault()
    {
        let healthSesstion = CISettings.sessionName()
        defaultHealtSession = healthSesstion
        
        let preferredLanguage = NSLocale.preferredLanguages()[0] as String
        if preferredLanguage == "en-US"{
           defaultHealtSession = "Health Session"
        }else{
            defaultHealtSession = "sesiones de salud"
        }
    }
    
//	func exitComplete() {
//		
//		rootNavigationController.popToRootViewControllerAnimated(true)
//        let notifications = UIApplication.sharedApplication().scheduledLocalNotifications
//        let context =  NSManagedObjectContext.MR_defaultContext()
//        let occurance = CICalendarEventOccurrence.MR_findAllInContext(context)
//        var occuranceIDs = [String]()
//        for occurances in occurance {
//            occuranceIDs.append(occurances.identifier!)
//        }
//        for notification in notifications!{
//            let info:[NSObject:AnyObject] = notification.userInfo!
//            let currentinfo = info["CalendarId"]
//            if occuranceIDs.contains(currentinfo! as! String) {
//                UIApplication.sharedApplication().cancelLocalNotification(notification)
//            }
//        }
//		/*
//		Show alert
//		*/
//		let title = NSLocalizedString("Completed", comment: "")
//		let message = String(format:NSLocalizedString("Your Health Session is completed!", comment: ""))
//        // need NSLocalizedString
//		CIAppDelegate.sharedDelegate().showGeneralAlert(message, withTitle:title)
//	}
    
    func exitComplete() {
        
        rootNavigationController.popToRootViewControllerAnimated(true)
        let notifications = UIApplication.sharedApplication().scheduledLocalNotifications
        let context =  NSManagedObjectContext.MR_defaultContext()
        let occurance = CICalendarEventOccurrence.MR_findAllInContext(context) as! [CICalendarEventOccurrence]
        var occuranceIDs = [String]()
        for occurances in occurance {
            occuranceIDs.append(occurances.identifier!)
        }
        for notification in notifications!{
            let info:[NSObject:AnyObject] = notification.userInfo!
            let currentinfo = info["CalendarId"]
            if occuranceIDs.contains(currentinfo! as! String) {
                UIApplication.sharedApplication().cancelLocalNotification(notification)
            }
        }

        /*
         Show alert
         */
        let title = "Completed"
        let message = String(format:"Your %@ is completed!", CISettings.sessionName())
        CIAppDelegate.sharedDelegate().showGeneralAlert(message, withTitle:title)
    }

    
    func SessionFailure(){
        
        rootNavigationController.popToRootViewControllerAnimated(true)

        let title = NSLocalizedString("Failed", comment: "")
        let message = String(format:NSLocalizedString("Your Health Session failed to launch!", comment:""))
        CIAppDelegate.sharedDelegate().showGeneralAlert(message, withTitle:title)

    }
	
	func getCurrentQuestion() -> CIProtocolElement? {
		
		return CIHealthSessionInteractor.sharedInteractor.getCurrentQuestion()
	}
	
	var healthSessionWireframe: CIHealthSessionWireframe?
}

//MARK:- Text and Media screen

extension CIHealthSessionPresenter : HealthSessionTextMediaViewControllerDelegate {
	
    func setupTextMediaViewController(controller: HealthSessionTextMediaViewController) {
        
        let interactor = CIHealthSessionInteractor.sharedInteractor
        
        let protocolElement = interactor.getCurrentQuestion()!//TODO: an Interactor MUSTN'T return any CoreData or other service-related stuff to a Presenter
        let element = protocolElement.element
        
        controller.title = element!.name
        controller.text = element!.text?.text
        
        var media: HealthSessionTextMediaViewController.Media?
        
        let elementMedia = element!.media
        
        var mediaTypeAPI = ""
        
        if elementMedia != nil && elementMedia?.type == nil{
        
            if elementMedia.contentType.localizedCaseInsensitiveContainsString("video") {
                mediaTypeAPI = "Video"
            }
            else if(elementMedia.contentType.localizedCaseInsensitiveContainsString("image")){
                mediaTypeAPI = "Image"
            }
        
        }
        else if elementMedia?.type != nil{
            mediaTypeAPI = elementMedia!.type!
        }
        
        if let mediaURLString = elementMedia?.mediaUrl {
            
            if let mediaType = interactor.mediaTypeForAPIName(mediaTypeAPI), let mediaURL = NSURL(string: mediaURLString) {
                
                var thumbnailURL: NSURL?
                
                if let thumbnailURLString = elementMedia?.thumbnailUrl {
                    
                    thumbnailURL = NSURL(string: thumbnailURLString)
                }
                
                media = HealthSessionTextMediaViewController.Media(URL: mediaURL, type: mediaType, thumbnailURL: thumbnailURL)
            }
        }
        
        controller.media = media
        
        controller.presenter = self
    }
    
    func textMediaViewController(controller: HealthSessionTextMediaViewController, didStartPlayingVideoWithURL videoURL: NSURL) {
        
        healthSessionWireframe?.presentVideoControllerWithPresentingViewController(controller) {
            
            /*
             Setup the video controller
             */
            (videoController: AVPlayerViewController) -> Void in
            
            let player = AVPlayer(URL: videoURL)
            player.play()
            
            videoController.player = player
        }
    }
    
    func textMediaViewControllerDidFinish(controller: HealthSessionTextMediaViewController) {
        
        /*
         User finished viewing the Text&Media screen. Proceed with the Health Session
         */
        CIHealthSessionInteractor.sharedInteractor.next(nil)
    }
}


//MARK:- Choice screen

extension CIHealthSessionPresenter : HealthSessionMeasurementChoiceViewControllerDelegate {
	
    func showChoiceScreen(name:String?) {
        
        let storyboard = UIStoryboard(name: "HealthSessionMeasurement", bundle: nil)
        let choiceViewController = storyboard.instantiateViewControllerWithIdentifier("HealthSessionMeasurementChoiceViewController") as! HealthSessionMeasurementChoiceViewController
        
        choiceViewController.interactor = CIHealthSessionInteractor.sharedInteractor
        choiceViewController.presenter = CIHealthSessionPresenter.sharedPresenter
        
        choiceViewController.calendarName = name
        
        healthSessionWireframe?.showScreen(choiceViewController, withNavigationController: rootNavigationController)
    }
    
    func choiceViewController(controller: HealthSessionMeasurementChoiceViewController, didSelectInputType measurementCollectType: CIVitalOptionsType) {
        
        /*
         The collect type has been defined by patient. Retry the taking measurement procedure
         */
        let currentQuestion = CIHealthSessionInteractor.sharedInteractor.getCurrentQuestion()
        CIHealthSessionInteractor.sharedInteractor.progressToMeasurementElement(currentQuestion!, withCollectType: measurementCollectType)
    }
}

//MARK:- Manual Input screen

extension CIHealthSessionPresenter : CIVitalSignInputViewControllerDelegate {
	
    func showManualInputScreenWithMeasurementType(measurementType: CIMeasurementType) {
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let manualInputViewController = storyboard.instantiateViewControllerWithIdentifier("CIVitalSignInputViewController") as! CIVitalSignInputViewController
        
        manualInputViewController.measurementType = measurementType
        manualInputViewController.delegate = self
        
        healthSessionWireframe?.showScreen(manualInputViewController, withNavigationController: rootNavigationController)
    }
    
    func vitalSignInputController(controller: CIVitalSignInputViewController, didCompleteWithMeasurement manualMeasurementData: CIManualMeasurement) {
        
        /*
         User entered a measurement successfully. Reset the retry counter
         */
        resetRetryCounter()
        
        /*
         Persist the measurement
         */
        let manager = CIAppDelegate.sharedDelegate().applianceManager
        
        let measurement = manager.saveMeasurement(manualMeasurementData.type,
                                                  dateCaptured: manualMeasurementData.dateCaptured,
                                                  value1: manualMeasurementData.value1,
                                                  value2: manualMeasurementData.value2,
                                                  value3: manualMeasurementData.value3,
                                                  value4: manualMeasurementData.value4,
                                                  peakFlowAutomated: false,
                                                  pendingAdHocUpload: false)
        
        CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
        
        /*
         Show the Result screen
         */
        let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
        showMeasurementResultScreenWithData(measurementData)
    }
    
    func vitalSignInputControllerDidCancel(controller: CIVitalSignInputViewController) {
        
        /*
         User cancelled the measurement input. Ask for retry, if there are attempts left
         */
        
        cancelledMeasurement = controller.cancelledmeasurement

        askForRetryIfPossible()
        
    }
}

//Relaunch Measurement when flow interrupts
extension CIHealthSessionPresenter{
    
    func relaunchFlowWithMeasurment(measurement:CIMeasurement) -> () {
        
        let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
        showMeasurementResultScreenWithData(measurementData)

    }

}

//MARK:- Wireless PeakFlow measurement screen


extension CIHealthSessionPresenter: PFMResultsDelegate {
	
    func showWirelessPeakFlowScreen() {
        
        let peakFlowStoryboard = UIStoryboard(name: "PeakFlowMeterStoryboard", bundle: nil)
        let peakFlowWirelessViewController = peakFlowStoryboard.instantiateInitialViewController() as! PFMRootViewController
        peakFlowWirelessViewController.resultsDelegate = self
        
        healthSessionWireframe?.presentViewController(peakFlowWirelessViewController, withPresentingViewController: rootNavigationController)
    }
    
    func peakFlowViewController(peakFlowViewController: PFMRootViewController, didCaptureResultWithPef pef: Int, fev: Float, fvc: Float, ratio: Float, onDate date: NSDate) {
        
        peakFlowViewController.dismissViewControllerAnimated(true) {
            
            /*
             The measurement is successfully taken. Reset the retry counter
             */
            self.resetRetryCounter()
            
            /*
             Persist the measurement
             */
            let manager = CIAppDelegate.sharedDelegate().applianceManager
            
            let measurement = manager.saveMeasurement(CIMeasurementTypePeakFlow,
                                                      dateCaptured: date,
                                                      value1: Double(pef),
                                                      value2: Double(fev),
                                                      value3: Double(fvc),
                                                      value4: Double(ratio),
                                                      peakFlowAutomated: true,
                                                      pendingAdHocUpload: false)
            
            CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
            
            /*
             Show the Result screen
             */
            let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
            self.showMeasurementResultScreenWithData(measurementData)
        }
    }
    
    func peakFlowViewControllerDidCancel(peakFlowViewController: PFMRootViewController) {
        
        peakFlowViewController.dismissViewControllerAnimated(true) {
            
            /*
             Something went wrong. Ask for retry, if there are attempts left
             */
            let measurment = CIManualMeasurement()
            measurment.type = CIMeasurementTypePeakFlow
            measurment.value1 = -9999.99;
            measurment.value2 = -9999.99;
            measurment.value3 = -9999.99;
            measurment.value4 = -9999.99;
            measurment.dateCaptured = NSDate();
            self.cancelledMeasurement = measurment
            self.askForRetryIfPossible()
        }
    }
    
}

//MARK:- AnD BP integration with the app
extension CIHealthSessionPresenter:CIBluetoothReadingViewControllerDelegate{
    
    func showscreenwithAnDBP() ->() {
        
        let AnDBPcuffStoryboard = UIStoryboard(name: "CIBluetoothReading", bundle: nil)
        let AnDBPviewcontroller:CIBluetoothReadingViewController = AnDBPcuffStoryboard.instantiateInitialViewController() as! CIBluetoothReadingViewController
        AnDBPviewcontroller.isfromHealthSession = 1
        AnDBPviewcontroller.delegate = self
        AnDBPviewcontroller.callingController = rootNavigationController
        rootNavigationController.pushViewController(AnDBPviewcontroller, animated: true)
        
    }
    
    func BluetoothDevicedidcapturemeasurment(measurement:CIMeasurement) -> () {
        
        CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
        /*
         Show the Result screen
         */
        let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
        self.showMeasurementResultScreenWithData(measurementData)
        
    }
    
    func BPCuffdidCancelMeasurment(cancelledmeasurement:CIManualMeasurement) {
        print(cancelledMeasurement)
        self.cancelledMeasurement = cancelledmeasurement
        self.askForRetryIfPossible()
        
    }
    
}


extension CIHealthSessionPresenter:CINoninPulseOxHealthSessionDelegate{

    func showscreenwithNoninPulseOx() -> ()
    {
        let NoninStoryboard = UIStoryboard(name: "NoninPulseOxStoryboard" , bundle: nil)
        let Noninviewcontroller = NoninStoryboard.instantiateInitialViewController() as! CINoninInputViewController
        Noninviewcontroller.HealthSessionDelegate = self;
        Noninviewcontroller.isfromHealthSession = 1
        rootNavigationController.pushViewController(Noninviewcontroller, animated: true)
    }
    
    func NoninPulseOxdidcapturemeasurment(measurement:CIMeasurement) -> () {

        CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
        /*
         Show the Result screen
         */
        let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
        self.showMeasurementResultScreenWithData(measurementData)
        
    }
    
    func NoninPulseOxdidCancelMeasurment(cancelledmeasurement:CIManualMeasurement){
        cancelledMeasurement = cancelledmeasurement
        self.askForRetryIfPossible()
    }
}



//AnD weight Scale integration with Health Session
extension CIHealthSessionPresenter:AnDWeightScaleViewControllerMeasurement{
    
    func showscreenwithAnDWS() ->() {
        
        let AnDWSStoryboard = UIStoryboard(name: "andWeightScaleStoryboard", bundle: nil)
        let AnDWSviewcontroller = AnDWSStoryboard.instantiateInitialViewController() as! AnDWeightScaleViewController
        AnDWSviewcontroller.isfromHealthSession = 1
        AnDWSviewcontroller.delegate = self
        rootNavigationController.pushViewController(AnDWSviewcontroller, animated: true)
        
    }
    
    func AnDWeightScaledidcapturemeasurment(measurement:CIMeasurement) -> () {
        
        CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
        /*
         Show the Result screen
         */
        let measurementData = self.dynamicType.measurementDataForMeasurement(measurement)
        self.showMeasurementResultScreenWithData(measurementData)
        
    }
    
    func WeightScaledidCancelMeasurment(measurement:CIManualMeasurement) {
        cancelledMeasurement = measurement
        self.askForRetryIfPossible()
        
    }

}


//MARK:- External Measurement Flow finalization

extension CIHealthSessionPresenter {
	
    func onExternalMeasurementDataReceived(notification: NSNotification) {
        
        CISettings.setHSExternalMeasurement(false)
        
        var measurement: CIMeasurement?
        
        let dict = notification.userInfo!
        var treatAsHSMeasurement: ObjCBool = ObjCBool(true)//we try to store the measurement as belonging to the health session, ie non-adhoc
        let applianceManager = CIAppDelegate.sharedDelegate().applianceManager
        
        let error = applianceManager.handleAppDataReceived(dict, treatAsHealthSessionMeasurement: &treatAsHSMeasurement, measurement: &measurement)
        
        if error == CIMeasurementAppErrorCodeNone && Bool(treatAsHSMeasurement) {
            
            /*
             The measurement is saved for the health session, no errors are occured. Reset the retry counter
             */
            resetRetryCounter()
            
            /*
             Link the measurement to the session element
             */
            CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:false)
            
            /*
             Proceed to the Result screen
             */
            let measurementData = self.dynamicType.measurementDataForMeasurement(measurement!)
            showMeasurementResultScreenWithData(measurementData)
        }
        else {
            
            /*
             Some error has occured, or the measurement was saved ad-hoc. Ask for retry, if there are attempts left
             */
            let appDelegate = CIAppDelegate.sharedDelegate()
            
            cancelledMeasurement = appDelegate.cancelledmeasurement
            
            askForRetryIfPossible()
        }
    }
}

//MARK:- Retry screen

extension CIHealthSessionPresenter : HealthSessionMeasurementRetryViewControllerDelegate {
	
    private func askForRetryIfPossible() {
        
        /*
         Patient has 2 retries (so it's 3 attempts in sum)
         */
        let retryCount = CISettings.HSMeasurementRetryCount()
        
        if retryCount < 2 {
            
            /*
             Show retry screen
             */
            CISettings.setHSMeasurementRetryCount(retryCount + 1)
            showRetryScreen()
        }
        else {
            
            /*
             Proceed to the next element
             */
            resetRetryCounter()
            /*
             Persist the measurement
             */
            let manager = CIAppDelegate.sharedDelegate().applianceManager
            
            let measurement = manager.saveMeasurement(cancelledMeasurement.type,
                                                      dateCaptured: cancelledMeasurement.dateCaptured,
                                                      value1: cancelledMeasurement.value1,
                                                      value2: cancelledMeasurement.value2,
                                                      value3: cancelledMeasurement.value3,
                                                      value4: cancelledMeasurement.value4,
                                                      peakFlowAutomated: false,
                                                      pendingAdHocUpload: false)
            
            CIHealthSessionInteractor.sharedInteractor.CancelledMeasurement = "true"
            
            CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(measurement, withNilNext:true)
            
          
        }
    }
    
    func tryCancelMeasurement() {
        askForRetryIfPossible()
    }
    
    func showRetryScreen() {
        
        let storyboard = UIStoryboard(name: "HealthSessionMeasurement", bundle: nil)
        let retryViewController = storyboard.instantiateViewControllerWithIdentifier("HealthSessionMeasurementRetryViewController") as! HealthSessionMeasurementRetryViewController
        
        let manager = CIAppDelegate.sharedDelegate().applianceManager
        
        let measurement = manager.saveMeasurement(cancelledMeasurement.type,
                                                  dateCaptured: cancelledMeasurement.dateCaptured,
                                                  value1: cancelledMeasurement.value1,
                                                  value2: cancelledMeasurement.value2,
                                                  value3: cancelledMeasurement.value3,
                                                  value4: cancelledMeasurement.value4,
                                                  peakFlowAutomated: false,
                                                  pendingAdHocUpload: false)

        
        retryViewController.cancelledMeasurement = measurement
        
        let currentQuestion = CIHealthSessionInteractor.sharedInteractor.getCurrentQuestion()
        
        if let measurementType = currentQuestion!.element!.measurementType {
            
            let measurementType = CIMeasurementType(rawValue: measurementType.intValue)
            
            retryViewController.measurementType = measurementType
            
            
            if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true {
              
                retryViewController.calendarName =  CIHealthSessionInteractor.sharedInteractor.returndefaultsessionname()
                
            }
            else
            {
                let calendarItemId = CIHealthSessionInteractor.sharedInteractor.calendarEventOccurrenceId
                let calendarItem = CIHealthSessionManager.sharedManager.calendarItemForId(calendarItemId!)
                retryViewController.calendarName = calendarItem?.name
            }
            
            
        }else { //if currentQuestion?.element!.assessmentType == "Stethoscope" {
            
            retryViewController.assessmentTypeText = "Stethoscope";
            
        }
        
        retryViewController.presenter = self
        
        healthSessionWireframe?.showScreen(retryViewController, withNavigationController: rootNavigationController)
	}
	
	func retryViewController(controller: HealthSessionMeasurementRetryViewController, didFinishWithResult retry: Bool) {
		
		if retry {
			
			let currentQuestion = CIHealthSessionInteractor.sharedInteractor.getCurrentQuestion()
            
            if let assessmentType = currentQuestion?.element!.assessmentType {
                    CIHealthSessionInteractor.sharedInteractor.progressToAssesmentElement(currentQuestion!);
            }else{
               
                CIHealthSessionInteractor.sharedInteractor.progressToMeasurementElement(currentQuestion!, withCollectType: nil)
                
            }  
			
		}
		else {

			/*
			Proceed to the next element
			*/
			resetRetryCounter()
			CIHealthSessionInteractor.sharedInteractor.submitSessionMeasurement(nil, withNilNext:true)
		}
	}
	
    func resetRetryCounter() {
		CISettings.setHSMeasurementRetryCount(0)
	}
}

//MARK:- Result screen

extension CIHealthSessionPresenter : HealthSessionMeasurementResultViewControllerDelegate {
	
    private class func measurementDataForMeasurement(measurement: CIMeasurement) -> [MeasurementData] {
        
        /*
         The system supports 7 types of Measurements
         */
        var measurementData: [MeasurementData] = []
        
        guard let values = measurement.values?.allObjects as? [CIMeasurementValue] else {
            return measurementData
        }
        
        guard let measurementType = measurement.type else {
            return measurementData
        }
        
        let type = CIMeasurementType(rawValue: measurementType.intValue)
        
        switch type {
            
        case CIMeasurementTypeBloodSugar:
            
            /*
             Sugar, displayed in one line:
             
             CIMeasurementTypeBloodSugar
             CIMeasurementValueTypeGlucose
             */
            guard let value = values.first?.value?.intValue else {
                return measurementData
            }
            
            let data = MeasurementData(type: "Blood Sugar", value: "\(value)", unit: UOM_DISPLAY_MGDL)
            measurementData.append(data)
            
        case CIMeasurementTypeBloodPressure:
            
            /*
             Pressure, displayed in two lines:
             
             CIMeasurementTypeBloodPressure
             CIMeasurementValueTypeSystolic
             CIMeasurementValueTypeDiastolic
             optional:
             CIMeasurementValueTypePulse
             */
            guard let systolic = filterValues(values, withValueType: CIMeasurementValueTypeSystolic)?.value?.intValue, let diastolic = filterValues(values, withValueType: CIMeasurementValueTypeDiastolic)?.value?.intValue else {
                return measurementData
            }
            
            let pressureData = MeasurementData(type: "Blood Pressure", value: "\(systolic)/\(diastolic)", unit: UOM_DISPLAY_MMHG)
            measurementData.append(pressureData)
            
            /*
             Heart Rate (optional)
             */
            let pulse = filterValues(values, withValueType: CIMeasurementValueTypePulse)?.value?.intValue
            if let pulse = pulse {
                
                let pulseData = MeasurementData(type: "Heart Rate", value: "\(pulse)", unit: UOM_DISPLAY_BPM)
                measurementData.append(pulseData)
            }
            
        case CIMeasurementTypeWeight:
            
            /*
             Weight, displayed in one line:
             
             CIMeasurementTypeWeight
             CIMeasurementValueTypeWeight
             */
            guard let value = values.first?.value?.floatValue else {
                return measurementData
            }
            
            let data = MeasurementData(type: "Weight", value: String(format: "%.1f", value), unit: UOM_DISPLAY_LBS)
            measurementData.append(data)
            
        case CIMeasurementTypeOxygen:
            
            /*
             Oxygen, displayed in two lines:
             
             CIMeasurementTypeOxygen
             CIMeasurementValueTypeOxygen
             optional:
             CIMeasurementValueTypePulse
             */
            guard let oxygen = filterValues(values, withValueType: CIMeasurementValueTypeOxygen)?.value?.floatValue else {
                return measurementData
            }
            
            let oxygenData = MeasurementData(type: "Oxygen", value: String(format: "%.1f", oxygen), unit: UOM_DISPLAY_PCT)
            measurementData.append(oxygenData)
            
            /*
             Heart Rate (optional)
             */
            let pulse = filterValues(values, withValueType: CIMeasurementValueTypePulse)?.value?.intValue
            if let pulse = pulse {
                
                let pulseData = MeasurementData(type: "Heart Rate", value: "\(pulse)", unit: UOM_DISPLAY_BPM)
                measurementData.append(pulseData)
            }
            
        case CIMeasurementTypePeakFlow:
            
            /*
             Peak Flow, displayed in 4 lines. All are optional, but at least one should present:
             
             CIMeasurementTypePeakFlow
             CIMeasurementValueTypePeakExp
             CIMeasurementValueTypeForcedExp
             CIMeasurementValueTypeForcedVitalCap
             CIMeasurementValueTypeFEV1Ratio
             */
            let peakExp = filterValues(values, withValueType: CIMeasurementValueTypePeakExp)?.value?.intValue
            if let peakExp = peakExp {
                
                let peakExpData = MeasurementData(type: "Peak Flow", value: "\(peakExp)", unit: UOM_DISPLAY_LMIN)
                measurementData.append(peakExpData)
            }
            
            let forcedExp = filterValues(values, withValueType: CIMeasurementValueTypeForcedExp)?.value?.floatValue
            if let forcedExp = forcedExp {
                
                let forcedExpData = MeasurementData(type: "FEV1", value: String(format: "%.2f", forcedExp), unit: UOM_DISPLAY_FEV)
                measurementData.append(forcedExpData)
            }
            
            let forcedVitalCap = filterValues(values, withValueType: CIMeasurementValueTypeForcedVitalCap)?.value?.intValue
            if let forcedVitalCap = forcedVitalCap {
                
                let fvcData = MeasurementData(type: "Forced Vital Capacity", value: "\(forcedVitalCap)", unit: UOM_DISPLAY_FVC)
                measurementData.append(fvcData)
            }
            
            let fevRatio = filterValues(values, withValueType: CIMeasurementValueTypeFEV1Ratio)?.value?.intValue
            if let fevRatio = fevRatio {
                
                let fevRatioData = MeasurementData(type: "FEV1/FVC", value: "\(fevRatio)", unit: UOM_DISPLAY_FEV1_FCC_Ratio)
                measurementData.append(fevRatioData)
            }
            
        case CIMeasurementTypePedometer:
            
            /*
             Steps, displayed in two lines. All are optional, but at least one should present:
             
             CIMeasurementTypePedometer
             CIMeasurementValueTypeWalkingSteps
             CIMeasurementValueTypeRunningSteps
             */
            let walking = filterValues(values, withValueType: CIMeasurementValueTypeWalkingSteps)?.value?.intValue
            if let walking = walking {
                
                let walkingData = MeasurementData(type: "Walking Steps", value: "\(walking)", unit: UOM_DISPLAY_WALK_STEPS)
                measurementData.append(walkingData)
            }
            
            let running = filterValues(values, withValueType: CIMeasurementValueTypeRunningSteps)?.value?.intValue
            if let running = running {
                
                let runningData = MeasurementData(type: "Running Steps", value: "\(running)", unit: UOM_DISPLAY_RUN_STEPS)
                measurementData.append(runningData)
            }
            
        case CIMeasurementTypeTemperature:
            
            /*
             Temperature, displayed in one line:
             
             CIMeasurementTypeTemperature
             CIMeasurementValueTypeTemperature
             */
            guard let value = values.first?.value?.floatValue else {
                return measurementData
            }
            
            let data = MeasurementData(type: "Temperature", value: String(format: "%.2f", value), unit: UOM_DISPLAY_DEGF)
            measurementData.append(data)
            
        default:
            
            assertionFailure("Unknown Measurement type: \(type)")
        }
        
        return measurementData
    }
    
    private class func filterValues(values: [CIMeasurementValue], withValueType valueType: CIMeasurementValueType) -> CIMeasurementValue? {
        
        let value = values.filter {
            
            guard let typeId = $0.typeId?.intValue else {
                return false
            }
            
            let type = CIMeasurementValueType(UInt32(typeId))
            return type == valueType
            }.first
        
        return value
    }
    
    private func showMeasurementResultScreenWithData(data: [MeasurementData]) {
        
        let storyboard = UIStoryboard(name: "HealthSessionMeasurement", bundle: nil)
        let resultViewController = storyboard.instantiateViewControllerWithIdentifier("HealthSessionMeasurementResultViewController") as! HealthSessionMeasurementResultViewController
        
        resultViewController.measurements = data

        if CIHealthSessionInteractor.sharedInteractor.FetchDefaultSessionState() == true{
            resultViewController.calendarName =  CIHealthSessionInteractor.sharedInteractor.returndefaultsessionname()
            
            resultViewController.presenter = self
            
            healthSessionWireframe?.showScreen(resultViewController, withNavigationController: rootNavigationController)

        }
        else
        {
            let calendarItemId = CIHealthSessionInteractor.sharedInteractor.calendarEventOccurrenceId
            let calendarItem = CIHealthSessionManager.sharedManager.calendarItemForId(calendarItemId!)
            resultViewController.calendarName = calendarItem?.name
            
            resultViewController.presenter = self
            
            healthSessionWireframe?.showScreen(resultViewController, withNavigationController: rootNavigationController)
        }
	}
	
	func resultViewControllerDidFinish(controller: HealthSessionMeasurementResultViewController) {
		CIHealthSessionInteractor.sharedInteractor.next(nil)
	}
}

private extension CIHealthSessionPresenter {
	
	var rootNavigationController: UINavigationController {
		
		return CIAppDelegate.sharedDelegate().window.rootViewController as! UINavigationController
	}
	
	typealias MeasurementData = HealthSessionMeasurementResultViewController.MeasurementData
}
