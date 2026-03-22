//
//  ViewController.swift
//  alivecor-test
//
//  Created by Joseph A. Bennett on 5/5/21.
//

import UIKit
import MessageUI

class ViewController: UIViewController {
	
	var aliveCor: AliveCor?

	override func viewDidLoad() {
		super.viewDidLoad()
		// Do any additional setup after loading the view.
		
		aliveCor = AliveCor()
		aliveCor?.authorizeFailure = { reason in
			print ("***** authorizeFailure: \(reason)")
		}
		
		aliveCor?.authorizeSuccess = {
			print ("***** authorizeSuccess!")
			
			self.aliveCor?.measure()
		}
		
		aliveCor?.measurementSuccess = { measurement in
			print ("**** measurementSuccess: \(measurement)")
			
			do {
				var measureDict: [ String : String]
				
				if let jsonData = measurement.data(using: .utf8) {
					measureDict	= try JSONDecoder().decode([ String : String ].self, from: jsonData)
				}
				else {
					measureDict = [ String : String]()
				}
				
				for (key, value) in measureDict {
					print ("KEY: \(key) -> VAL: \(value)")
				}
				
				self.sendResult(measureDict)
			}
			catch {
				print ("**** Cannot parse the result: \(error.localizedDescription)")
			}

		}
		
		aliveCor?.measurementFailure = {
			print ("**** measurementFailure")
		}
		
		aliveCor?.authorize(bundleID: "bid1", partnerID: "PKtxN7pRrqW1blMCcH4Ac66ta5rflozk", teamID: "Fs0ZK1raZi5KidNtCyK9b4nyh6gkq4ah")
	}
}

extension ViewController: MFMailComposeViewControllerDelegate {
	
	func sendResult(_ result: [String : String]) {
		
		if MFMailComposeViewController.canSendMail() {
			let mailVC = MFMailComposeViewController()
			mailVC.mailComposeDelegate = self // Extremely important to set the --mailComposeDelegate-- property, NOT the --delegate-- property
			mailVC.setSubject("EKG Result")

			do {
				let pdfData = try Data(contentsOf: URL(fileURLWithPath: result["PDF"]!))
				mailVC.addAttachmentData(pdfData, mimeType: "application/pdf", fileName: "report.pdf")
			}
			catch {
				print ("Error adding PDF: \(error.localizedDescription)")
			}
			
			do {
				let origATC = try Data(contentsOf: URL(fileURLWithPath: result["ATC_Original"]!))
				mailVC.addAttachmentData(origATC, mimeType: "application/binary", fileName: "original.atc")
			}
			catch {
				print ("Error adding Original ATC: \(error.localizedDescription)")
			}

			do {
				let origATC = try Data(contentsOf: URL(fileURLWithPath: result["ATC_Enhanced"]!))
				mailVC.addAttachmentData(origATC, mimeType: "application/binary", fileName: "enhanced.atc")
			}
			catch {
				print ("Error adding Enhanced ATC: \(error.localizedDescription)")
			}

			self.present(mailVC, animated: true, completion: nil)
		}
		else {
			print ("Cannot send mail!!!!!!!")
		}
	}
	
	func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
		controller.dismiss(animated: true, completion: nil)
	}
}
