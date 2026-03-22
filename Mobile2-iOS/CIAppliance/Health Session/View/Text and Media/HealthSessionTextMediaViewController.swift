//
//  HealthSessionTextMediaViewController.swift
//  CIAppliance
//
//  Created by Igor Vasilev on 2/9/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

protocol HealthSessionTextMediaViewControllerDelegate : NSObjectProtocol {

	func textMediaViewController(controller: HealthSessionTextMediaViewController, didStartPlayingVideoWithURL videoURL: NSURL)
	func textMediaViewControllerDidFinish(controller: HealthSessionTextMediaViewController)
}

class HealthSessionTextMediaViewController: CIHealthSessionBaseViewController {

	override var title: String? {

		didSet {
			refreshHeader()
		}
	}
	
	var text: String? {
		
		didSet {
			refreshTextLabel()
		}
	}

	var media: Media? {
		
		didSet {
			refreshMediaUI()
		}
	}
	
	@IBOutlet private weak var textLabel: UILabel!
	@IBOutlet private weak var imageView: UIImageView!
	@IBOutlet private weak var playButton: UIButton!
	@IBOutlet private weak var nextButton: CIButton!

	@IBOutlet private weak var headerOffset: NSLayoutConstraint!
	
	/*
	These constraints are going to be activated/deactivated programmatically, hence should be strong-referenced
	*/
	@IBOutlet private var textLabelTopOffset: NSLayoutConstraint!
	@IBOutlet private var textLabelBottomOffset: NSLayoutConstraint!
	
	enum MediaType: Int {
		
		case Image
		case Video
	}
	
	class Media: NSObject, NSCoding {
		
		init(URL anURL: NSURL, type aType: MediaType, thumbnailURL aThumbnailURL: NSURL?) {
			
			URL = anURL
			type = aType
			thumbnailURL = aThumbnailURL
			
			super.init()
		}
		
		required init?(coder aDecoder: NSCoder) {// NS_DESIGNATED_INITIALIZER
			
			guard
				let anURL = aDecoder.decodeObjectForKey("URL") as? NSURL,
				let typeNumber = aDecoder.decodeObjectForKey("type") as? NSNumber else {
					return nil
			}
			
			guard let aType = MediaType(rawValue: typeNumber.integerValue) else {
				return nil
			}
			
			URL = anURL
			type = aType
			thumbnailURL = aDecoder.decodeObjectForKey("thumbnailURL") as? NSURL
			
			super.init()
		}
		
		func encodeWithCoder(aCoder: NSCoder) {
			
			aCoder.encodeObject(URL, forKey: "URL")
			aCoder.encodeObject(thumbnailURL, forKey: "thumbnailURL")
			aCoder.encodeObject(NSNumber(integer: type.rawValue), forKey: "type")
		}
		
		let URL: NSURL
		let type: MediaType
		let thumbnailURL: NSURL?
	}
}

//MARK:- UI

extension HealthSessionTextMediaViewController {
	
	override func viewDidLoad() {

		super.viewDidLoad()
		
		setupUI()
         self.nextButton.setTitle(NSLocalizedString("Next", comment: ""), forState: UIControlState.Normal)
		refreshUI()
	}
	
	private func setupUI() {
		
		assert(isViewLoaded(), "HealthSessionTextMediaViewController: view hasn't been loaded yet")
		nextButton.buttonStyle = CIButtonStyleOrange
	}
	
	private func refreshUI() {
		
		refreshHeader()
		refreshTextLabel()
		refreshMediaUI()
	}
	
	private func refreshHeader() {
		
		guard isViewLoaded() else {
			return
		}
		
		header.title = title
	}
	
	private func refreshTextLabel() {

		guard isViewLoaded() else {
			return
		}
		
		textLabel.text = text
	}
	
	private func refreshMediaUI() {
		
		guard isViewLoaded() else {
			return
		}
		
		if let media = media {
			
			applyTextMediaLayout()
			
			switch media.type {
				
			case .Image:
				
				imageView.backgroundColor = UIColor.clearColor()
				
				let placeholderImage = UIImage(named: "Loading")
				imageView.setImageWithURL(media.URL, placeholderImage: placeholderImage)
				
				playButton.hidden = true
				
			case .Video:
				
				if let thumbnailURL = media.thumbnailURL {

					imageView.backgroundColor = UIColor.clearColor()
					
					let placeholderImage = UIImage(named: "Loading")
					imageView.setImageWithURL(thumbnailURL, placeholderImage: placeholderImage)
				}
				else {
					
					imageView.backgroundColor = UIColor.blackColor()
					imageView.image = nil
				}
				
				playButton.hidden = false
			}
		}
		else {
		
			applyTextOnlyLayout()

			imageView.backgroundColor = UIColor.clearColor()
			imageView.image = nil
			
			playButton.hidden = true
		}
	}
	
	private func applyTextMediaLayout() {
		
		/*
		Hide header
		*/
		headerOffset.constant = -header.frame.size.height
		
		/*
		Text Label srinks height of its panel
		*/
		textLabelTopOffset.active = true
		textLabelBottomOffset.active = true
	}
	
	private func applyTextOnlyLayout() {
		
		/*
		Show header
		*/
		headerOffset.constant = 0.0
		
		/*
		Text Label is centered vertically inside its panel
		*/
		textLabelTopOffset.active = false
		textLabelBottomOffset.active = false
	}
}

//MARK:- Actions

private extension HealthSessionTextMediaViewController {
	
	@IBAction private func onPlay() {
		
		guard let mediaType = media?.type where mediaType == .Video else {

			assertionFailure("Can't play non-video media")
			return
		}
		
		guard let videoURL = media?.URL else {
			
			assertionFailure("There is no video URL to play")
			return
		}
		
		delegate.textMediaViewController(self, didStartPlayingVideoWithURL: videoURL)
	}
	
	@IBAction private func onNext() {
		
		delegate.textMediaViewControllerDidFinish(self)
	}
	
	var delegate: HealthSessionTextMediaViewControllerDelegate {
		
		return presenter as! HealthSessionTextMediaViewControllerDelegate
	}
}

//MARK:- State Restoration

extension HealthSessionTextMediaViewController {
	
	override func encodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.encodeRestorableStateWithCoder(coder)
	
		/*
		Assume that the super implementation saves and restores the title automatically
		*/
		coder.encodeObject(text, forKey: "text")
		coder.encodeObject(media, forKey: "media")
	}
	
	override func decodeRestorableStateWithCoder(coder: NSCoder) {
		
		super.decodeRestorableStateWithCoder(coder)
		
		/*
		Both presenter and interactor are restored at this moment.
		Assume that the super implementation saves and restores the title automatically
		*/
		text = coder.decodeObjectForKey("text") as? String
		media = coder.decodeObjectForKey("media") as? Media
	}
}
