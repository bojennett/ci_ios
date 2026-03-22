//
//  HealthSessionMeasurementResultViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/1/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//


import UIKit


protocol HealthSessionMeasurementResultViewControllerDelegate : NSObjectProtocol {
	
	func resultViewControllerDidFinish(controller: HealthSessionMeasurementResultViewController)
}


class HealthSessionMeasurementResultViewController: CIHealthSessionBaseViewController {

	var measurements: [MeasurementData] = [] {
	
		didSet {
			refreshUI()
		}
	}
	
	@IBOutlet private weak var readingTextLabel: UILabel!
    
    @IBOutlet weak var nextStepBtn: CIButton!
	
	class MeasurementData: NSObject, NSCoding {
		
		init(type aType: String, value aValue: String, unit anUnit: String) {
			
			type = aType
			value = aValue
			unit = anUnit
			
			super.init()
		}
		
		required init?(coder aDecoder: NSCoder) {// NS_DESIGNATED_INITIALIZER
			
			guard
				let aType = aDecoder.decodeObjectForKey("type") as? String,
				let aValue = aDecoder.decodeObjectForKey("value") as? String,
				let anUnit = aDecoder.decodeObjectForKey("unit") as? String else {
					return nil
			}
			
			type = aType
			value = aValue
			unit = anUnit
			
			super.init()
		}
		
		func encodeWithCoder(aCoder: NSCoder) {
			
			aCoder.encodeObject(type, forKey: "type")
			aCoder.encodeObject(value, forKey: "value")
			aCoder.encodeObject(unit, forKey: "unit")
		}
		
		var type: String
		var value: String
		var unit: String
	}
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        refreshUI()
        
        self.nextStepBtn.setTitle(NSLocalizedString("Next Step", comment: ""), forState: UIControlState.Normal)
    }
    
}




private extension HealthSessionMeasurementResultViewController {
	
    func getSegmentFromKey(keyName: String) -> Int
    {
        var segIndex: Int = 0;
        let defaults = NSUserDefaults.standardUserDefaults()
        let segment = defaults.objectForKey(keyName)
        if (segment != nil) {
            segIndex = segment!.integerValue
        }
        return segIndex;
    }
    

    func refreshUI() {
		
		guard isViewLoaded() else {
			return
		}

		if measurements.count > 0 {

			let text = NSAttributedString(string: "").mutableCopy() as! NSMutableAttributedString
            var measurementValueText = NSString()

			let boldFont = UIFont.boldSystemFontOfSize(readingTextLabel.font.pointSize)
			for measurement in measurements {
                
                if measurement.value == "" && measurement.unit == ""
                {
                    print("%%%%%%%%%%%%%Crash")
                }
                
                var measurementValueString = "\(measurement.value)"
                var measurementUnitsString = "\(measurement.unit)"
                
				if text.length > 0 {
					text.appendAttributedString(NSAttributedString(string: "\n\n"))
				}
                
                if measurement.type == "Blood Sugar" {
                    measurement.type = NSLocalizedString("Blood Sugar", comment: "")

                    let segIndex = getSegmentFromKey(UOM_USERDEFAULT_KEY_GLUCOSE)
                    if (segIndex != 0) {
                        let glucoseValue:Double = Double (measurement.value)!
                        let convertedGlucoseValue = glucoseValue / 18;                      // convert mg/dL to mmol/L
                        measurementValueString = String(format:"%.1f", convertedGlucoseValue)
                        measurementUnitsString = UOM_DISPLAY_MMOLL
                    } else {
                        measurementValueString = String(format:"%d", Int (measurement.value)!)
                    }
                }
                else if measurement.type == "Temperature"
                {
                    measurement.type = NSLocalizedString("Temperature", comment: "")
                    
                    let segIndex = getSegmentFromKey(UOM_USERDEFAULT_KEY_TEMP)
                    if (segIndex != 0) {
                        let temperatureValue:Double = Double (measurement.value)!
                        let convertedTempValue1:Double = temperatureValue - 32;
                        let convertedTempValue2:Double = convertedTempValue1 * 5;
                        let convertedTempValue3:Double = convertedTempValue2 / 9;        // convert F to C
                        measurementValueString = String(format:"%.1f", convertedTempValue3)
                        measurementUnitsString = UOM_DISPLAY_DEGC
                    } else {
                        measurementValueString = String(format:"%.1f", Double (measurement.value)!)
                    }
                }
                else if measurement.type == "Weight"
                {
                    measurement.type = NSLocalizedString("Weight", comment: "")
                    
                    let segIndex = getSegmentFromKey(UOM_USERDEFAULT_KEY_WEIGHT)
                    if (segIndex != 0) {
                        let wtValue:Double = Double (measurement.value)!
                        let convertedWeightValue:Double = wtValue / 2.20462;        // convert Lb to Kg
                        //let convertedWeightValue:Double = wtValue / 2.204;        // convert Lb to Kg
                        measurementValueString = String(format:"%.2f", convertedWeightValue)
                        measurementUnitsString = UOM_DISPLAY_KILO
                    } else {
                        measurementValueString = String(format:"%.1f", Double (measurement.value)!)
                    }
                }
                else if measurement.type == "Oxygen"
                {
                    measurement.type = NSLocalizedString("Oxygen", comment: "")
                }
                else if measurement.type == "Blood Pressure"
                {
                    measurement.type = NSLocalizedString("Blood Pressure", comment: "")
                }
                else if measurement.type == "Heart Rate"
                {
                    measurement.type = NSLocalizedString("Heart Rate", comment: "")
                }
                else if measurement.type == "Peak Flow"
                {
                    measurement.type = NSLocalizedString("Peak Flow", comment: "")
                }
                else if measurement.type == "FEV1"
                {
                    measurement.type = NSLocalizedString("FEV1", comment: "")
                }
                else if measurement.type == "Forced Vital Capacity"
                {
                    measurement.type = NSLocalizedString("Forced Vital Capacity", comment: "")
                }
                else if measurement.type == "FEV1/FVC"
                {
                    measurement.type = NSLocalizedString("FEV1/FVC", comment: "")
                }
                else if measurement.type == "Walking Steps"
                {
                    measurement.type = NSLocalizedString("Walking Steps", comment: "")
                }
                else if measurement.type == "Running Steps"
                {
                     measurement.type = NSLocalizedString("Running Steps", comment: "")
                }
                
               
                let measurementTitleText = String(format:NSLocalizedString("Your %@ reading was:\n", comment: ""), measurement.type)
				text.appendAttributedString(NSAttributedString(string: measurementTitleText))
				
                if measurement.unit == "steps/day"
                {
                    measurement.unit = NSLocalizedString("steps/day", comment: "")
                     measurementValueText = "\(measurement.value) \(measurement.unit)"
                }
               else if measurement.value == "-9999" || measurement.value == "0" || measurement.value == "0.00"{
                    measurement.value = "--"
                    measurementValueText = "\(measurement.value)"
                }
                else
                {
                    //measurementValueText = "\(measurement.value) \(measurement.unit)"
                    measurementValueText = measurementValueString + " " + measurementUnitsString
                }
                
				
				text.appendAttributedString(NSAttributedString(string: measurementValueText as String, attributes: [NSFontAttributeName : boldFont]))
			}

			readingTextLabel.attributedText = text
		}
		else {
			readingTextLabel.text = nil
		}
	}
}

//MARK:- Presenter communication

private extension HealthSessionMeasurementResultViewController {
	
	@IBAction func onNext() {
		
		let delegate = presenter as! HealthSessionMeasurementResultViewControllerDelegate
		delegate.resultViewControllerDidFinish(self)
	}
}

//MARK:- State Restoration

extension HealthSessionMeasurementResultViewController {

	override func encodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.encodeRestorableStateWithCoder(coder)
		coder.encodeObject(measurements, forKey:"measurements")
	}
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.decodeRestorableStateWithCoder(coder)
		
		/*
		Both presenter and interactor are restored at this moment
		*/
		if let decodedMeasurements = coder.decodeObjectForKey("measurements") as? [MeasurementData] {
			measurements = decodedMeasurements
		}
	}
}
