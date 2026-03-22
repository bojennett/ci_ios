//
//  AliveCorKitLiteController.swift
//  alivecor-test
//
//  Created by Joseph A. Bennett on 5/5/21.
//

import Foundation
import AliveCorKitLite

class acMonitor: NSObject {
	
	var done:((_ measurement: [ String : String])->())?
	var failed:(()->())?
	var canceled:(()->())?

	internal var mNavVC					: acNavViewController?
	internal var mMonitorVC				: ACKEcgMonitorViewController?
	internal var mMeasurementRun		: Bool = false
	internal var mACKError				: AutoreleasingUnsafeMutablePointer<ACKError?>?
	
	//--------------------------------------------------------------------------------
	// Function Name:
	//--------------------------------------------------------------------------------
	//
	//
	//
	//--------------------------------------------------------------------------------
	func start(deviceType: ACKDeviceType, leadsConfig: ACKLeadsConfig, filterType: ACKFilterType, maxDuration: Int, viewController: UIViewController) {
		log.v ("pushEcgMonitorViewControllerForDevice")
				
		let config = ACKEcgRecordingConfig(deviceType: deviceType, leadsConfig: leadsConfig, filterType: filterType, maxDuration: maxDuration, error: mACKError)
		
		if let error = mACKError {
			log.e ("\(error)")
			return
		}
		
		if let config = config {
			mMonitorVC = ACKEcgMonitorViewController(config: config)
			
			if let monitorView = mMonitorVC {
				monitorView.delegate = self

				mNavVC			= acNavViewController(rootViewController: monitorView)
				mNavVC?.disappeared	= {
					if (self.mMeasurementRun == false) {
						log.v ("Cancelled: Swiped down or hit cancel button")
						self.canceled?()
					}
				}

				if let navVC = mNavVC {
					viewController.present(navVC, animated: true, completion: { })
				}
				else {
					log.e ("Failed: No navigation controller")
					self.failed?()
				}
			}
			else {
				log.e ("Failed: No monitorView controller")
				self.failed?()
			}
		}
		else {
			log.e ("Failed: No configuration")
			self.failed?()
		}
	}
}

extension acMonitor: ACKEcgMonitorDelegate {
	
	func showCancelButton(in viewController: ACKEcgMonitorViewController) -> Bool {
		return true
	}
	
	func showSettingsButton(in viewController: ACKEcgMonitorViewController) -> Bool {
		return false
	}
	
	func ecgMonitorViewController(_ viewController: ACKEcgMonitorViewController, didCompleteRecording record: ACKEcgRecord?) {
		log.v ("ecgMonitorViewController:didCompleteRecording")
		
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
						log.e ("Failed: No navigation controller")
						self.failed?()
					}
					
				}
				else {
					log.e ("Failed: No monitor view controller")
					self.failed?()
				}
			}
		}
		else {
			log.e ("Failed: no valid recording")
			self.failed?()
		}
	}
	
	func ecgMonitorViewController(_ viewController: ACKEcgMonitorViewController, didCancelWithError error: ACKError?) {
		log.v ("ecgMonitorViewController:didCancelWithError")
		
		if let navVC = mNavVC {
			navVC.dismiss(animated: true) { }
		}
	}
}

extension acMonitor: ACKEcgPreviewDelegate {
	
	//--------------------------------------------------------------------------------
	//
	// Measurement is saved when the view stack is dismissed
	//
	//--------------------------------------------------------------------------------
	func ecgPreviewViewController(_ viewController: ACKEcgPreviewViewController, didFinishWith record: ACKEcgRecord?) {
		log.v ("ecgPreviewViewController:didFinishWith")
		
		var successful		= true
		var measurement		= [String : String]()

		if let navVC = mNavVC {
			
			if let record = record {
				if let evaluation = record.evaluationResult {
					if (evaluation.errors.count != 0) {
						log.e ("Evaluation errors: \(evaluation.errors)")
					}
					
					let algorithmResult = evaluation.kaiResult
					log.v ("Result: \(algorithmResult)")
					log.v ("Avg HR: \(evaluation.averageHeartRate)")
					
					measurement[CIKeys.epoch.rawValue]		= String(format: "%0.0f", Date().timeIntervalSince1970)
					measurement[CIKeys.ekg_result.rawValue]	= algorithmResult.rawValue
					measurement[CIKeys.heart_rate.rawValue]	= String(format: "%0.0f", evaluation.averageHeartRate)
				}
								
				let pdfConfig	= ACKPDFConfig(ecg: record)
				let pdfReport	= ACKPDFReport.pdfPath(for: pdfConfig, error: mACKError)
				
				if (mACKError != nil) {
					log.e ("Failed: There was a PDF error: \(mACKError!)")
					successful = false
				}
				
				if let pdfReport = pdfReport { measurement[CIKeys.pdf_report.rawValue] = pdfReport }
				else {
					log.e ("Failed: No PDF report generated!")
					successful = false
				}
				
				if let originalPath = record.originalPath { measurement[CIKeys.atc_original.rawValue]	= originalPath }
				else {
					log.e ("Failed: No ATC Original Report generated!")
					successful = false
				}

				if let enhancedPath = record.enhancedPath { measurement[CIKeys.atc_enhanced.rawValue]	= enhancedPath }
				else {
					log.e ("Failed: No ATC Enhanced Report generated!")
					successful = false
				}
			}
			else {
				log.e ("Failed: No valid recording")
				successful = false
			}
			
			navVC.dismiss(animated: true) {
				if (successful == true) { self.done?(measurement) }
				else { self.failed?() }
			}
		}
	}
	
	//--------------------------------------------------------------------------------
	//
	// Measurement is cancelled when the view stack is dismissed
	//
	//--------------------------------------------------------------------------------
	func ecgPreviewViewController(_ viewController: ACKEcgPreviewViewController, didCancelWith record: ACKEcgRecord?) {
		log.v ("ecgPreviewViewController:didCancelWith")
		
		if let navVC = mNavVC {
			navVC.dismiss(animated: true) {
				log.e ("Canceled:  Canceled after getting a measurement")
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
