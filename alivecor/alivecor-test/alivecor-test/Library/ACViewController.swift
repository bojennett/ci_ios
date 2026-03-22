//
//  AliveCorKitLiteController.swift
//  alivecor-test
//
//  Created by Joseph A. Bennett on 5/5/21.
//

import Foundation
import AliveCorKitLite

class ACViewController: NSObject {
	
	var done:((_ measurement: String)->())?
	var failed:(()->())?
	var canceled:(()->())?

	internal var mNavVC					: UINavigationController?
	internal var mMonitorVC				: ACKEcgMonitorViewController?
	internal var mMeasurementRun		: Bool = false
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func start(deviceType: ACKDeviceType, leadsConfig: ACKLeadsConfig, filterType: ACKFilterType, maxDuration: Int, viewController: UIViewController) {
	
		print ("pushEcgMonitorViewControllerForDevice")
		
		var error: AutoreleasingUnsafeMutablePointer<ACKError?>?
		
		let config = ACKEcgRecordingConfig(deviceType: deviceType, leadsConfig: leadsConfig, filterType: filterType, maxDuration: maxDuration, error: error)
		
		if let error = error {
			print ("error: \(error)")
			return
		}
		
		if let config = config {
			mMonitorVC = ACKEcgMonitorViewController(config: config)
			
			if let monitorView = mMonitorVC {
				monitorView.delegate = self

				mNavVC		= UINavigationController(rootViewController:monitorView)

				if let navVC = mNavVC {
					viewController.present(navVC, animated: true) {
						if (self.mMeasurementRun == false) {
							print ("Canceled due to down swipe")
							self.canceled?()
						}
					}
				}
				else {
					print ("Failed: No navigation controller")
					self.failed?()
				}
			}
			else {
				print ("Failed: No monitorView controller")
				self.failed?()
			}
		}
		else {
			print ("Failed: No configuration")
			self.failed?()
		}
	}
}

extension ACViewController: ACKEcgMonitorDelegate {
	
	func showCancelButton(in viewController: ACKEcgMonitorViewController) -> Bool {
		return true
	}
	
	func showSettingsButton(in viewController: ACKEcgMonitorViewController) -> Bool {
		return false
	}
	
	func ecgMonitorViewController(_ viewController: ACKEcgMonitorViewController, didCompleteRecording record: ACKEcgRecord?) {
		print ("ecgMonitorViewController:didCompleteRecording")
		
		if let record = record {
			let resultVC = ACKEcgPreviewViewController.init(record: record)
			
			if let resultVC = resultVC {
				resultVC.delegate = self
				
				if let _ = mMonitorVC {
					if let navVC = mNavVC {
						self.mMeasurementRun	= true
						navVC.pushViewController(resultVC, animated: true)
					}
					else {
						print ("Failed: No navigation controller")
						self.failed?()
					}
					
				}
				else {
					print ("Failed: No monitor view controller")
					self.failed?()
				}
			}
		}
		else {
			print ("Failed: no valid recording")
			self.failed?()
		}
	}
	
	func ecgMonitorViewController(_ viewController: ACKEcgMonitorViewController, didCancelWithError error: ACKError?) {
		print ("ecgMonitorViewController:didCancelWithError")
		
		if let navVC = mNavVC {
			navVC.dismiss(animated: true) {
				print ("Canceled: Hit cancel button before capturing")
				self.canceled?()
			}
		}
	}
}

extension ACViewController: ACKEcgPreviewDelegate {
	
	//--------------------------------------------------------------------------------
	//
	// Measurement is saved when the view stack is dismissed
	//
	//--------------------------------------------------------------------------------
	func ecgPreviewViewController(_ viewController: ACKEcgPreviewViewController, didFinishWith record: ACKEcgRecord?) {
		print ("ecgPreviewViewController:didFinishWith")
		
		var successful	= true
		var measurement	= [String : String]()

		if let navVC = mNavVC {
			
			if let record = record {
				if let evaluation = record.evaluationResult {
					if (evaluation.errors.count != 0) {
						print ("Evaluation errors: \(evaluation.errors)")
					}
					
					let algorithmResult = evaluation.kaiResult
					print ("Result: \(algorithmResult)")
					print ("Avg HR: \(evaluation.averageHeartRate)")
					
					measurement["Result"]		= algorithmResult.rawValue
					measurement["HeartRate"]	= String(format: "%0.0f", evaluation.averageHeartRate)
				}
				
				var error: AutoreleasingUnsafeMutablePointer<ACKError?>?
				
				let pdfConfig	= ACKPDFConfig(ecg: record)
				let pdfReport	= ACKPDFReport.pdfPath(for: pdfConfig, error: error)
				
				if (error != nil) {
					print ("Failed: There was a PDF error: \(error!)")
					successful = false
				}
				
				if let pdfReport = pdfReport {
					print ("PDF Report -> \(pdfReport)")
					measurement["PDF"]	= pdfReport
				}
				else {
					print ("Failed: No PDF report generated!")
					successful = false
				}
				
				if let originalPath = record.originalPath {
					print ("ATC Original Report -> \(originalPath)")
					measurement["ATC_Original"]	= originalPath
				}
				else {
					print ("Failed: No ATC Original Report generated!")
					successful = false
				}

				if let enhancedPath = record.enhancedPath {
					print ("ATC Enhanced Report -> \(enhancedPath)")
					measurement["ATC_Enhanced"]	= enhancedPath
				}
				else {
					print ("Failed: No ATC Enhanced Report generated!")
					successful = false
				}
			}
			else {
				print ("Failed: No valid recording")
				successful = false
			}
			
			//NSLog (@"enhancedPath: %@", self.record.enhancedPath);
			//NSLog (@"filesDirectory: %@", self.record.filesDirectory);
						
			//NSString *pdfReport = [ACKPDFReport pdfPathForConfig:config error:&error];
			
			navVC.dismiss(animated: true) {
				if (successful == false) {
					self.failed?()
				}
				else {
					do {
						let jsonData = try JSONEncoder().encode(measurement)
						if let jsonString = String(data: jsonData, encoding: .utf8) {
							self.done?(jsonString)
						}
						else { self.failed?() }
					}
					catch { self.failed?() }

				}
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	//
	// Measurement is cancelled when the view stack is dismissed
	//
	//--------------------------------------------------------------------------------
	func ecgPreviewViewController(_ viewController: ACKEcgPreviewViewController, didCancelWith record: ACKEcgRecord?) {
		print ("ecgPreviewViewController:didCancelWith")
		
		if let navVC = mNavVC {
			navVC.dismiss(animated: true) {
				print ("Canceled:  Canceled after getting a measurement")
				self.canceled?()
			}
		}

	}
	
	//--------------------------------------------------------------------------------
	//
	// Makes sure the "done" button is shown, so that a successful measurement can
	// be saved
	//
	//--------------------------------------------------------------------------------
	func showDoneButton(in viewController: ACKEcgPreviewViewController) -> Bool {
		return true
	}
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	// Makes sure the "cancel" button is shown, so that a measurement can be
	// discarded
	//
	//--------------------------------------------------------------------------------
	func showCancelButton(in viewController: ACKEcgPreviewViewController) -> Bool {
		return true
	}
}
