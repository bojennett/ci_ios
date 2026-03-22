//
//  PFMBarButtonItem.swift
//  CIAppliance
//
//  Created by Michael Kral Work on 2/2/16.
//  Copyright © 2016 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class PFMBarButtonItem: UIBarButtonItem {
    
    static func barButtonWithTitle(title :String, target :AnyObject, selector :Selector) -> UIBarButtonItem {
        
        let button = UIButton(type: .Custom)
        button.frame = CGRectMake(0, 0, 125, 44)
        button.titleLabel?.font = UIFont.systemFontOfSize(25)
        button.layer.masksToBounds = false
        button.layer.cornerRadius = 10
        button.layer.borderColor = UIColor.whiteColor().CGColor
        button.layer.borderWidth = 1
        button.backgroundColor = UIColor.clearColor()
        
        button.tintColor = UIColor.whiteColor()
        button.setTitle(title, forState: .Normal)
        
        button.addTarget(target, action: selector, forControlEvents: .TouchUpInside)
        let barItem = UIBarButtonItem(customView: button)
        
        return barItem
        
    }
    
    static func barButtonWithTitleForRetryButton(title :String, target :AnyObject, selector :Selector) -> UIBarButtonItem {
        
        let button = UIButton(type: .Custom);
        button.frame = CGRectMake(0, 0, 300, 44);
        button.titleLabel?.font = UIFont.systemFontOfSize(25);
        button.layer.masksToBounds = false;
        button.layer.cornerRadius = 10;
        button.layer.borderColor = UIColor.whiteColor().CGColor;
        button.layer.borderWidth = 1;
        button.backgroundColor = UIColor.clearColor();
        
        button.tintColor = UIColor.whiteColor();
        button.setTitle(title, forState: .Normal);
        
        button.addTarget(target, action: selector, forControlEvents: .TouchUpInside);
        let barItem = UIBarButtonItem(customView: button);
        
        return barItem;
        
    }
    
  static func barButtonWithTitleForRetryButtonSpanish(title :String, target :AnyObject, selector :Selector) -> UIBarButtonItem {

        let button = UIButton(type: .Custom);
        button.frame = CGRectMake(0, 0, 250, 44);
        button.titleLabel?.font = UIFont.systemFontOfSize(25);
        button.layer.masksToBounds = false;
        button.layer.cornerRadius = 10;
        button.layer.borderColor = UIColor.whiteColor().CGColor;
        button.layer.borderWidth = 1;
        button.backgroundColor = UIColor.clearColor();
        
        button.tintColor = UIColor.whiteColor();
        button.setTitle(title, forState: .Normal);
        
        button.addTarget(target, action: selector, forControlEvents: .TouchUpInside);
        let barItem = UIBarButtonItem(customView: button);
        
        return barItem;
        
    }
    static func barButtonWithTitleForOtherButtonSpanish(title :String, target :AnyObject, selector :Selector) -> UIBarButtonItem {
        
        let button = UIButton(type: .Custom);
        button.frame = CGRectMake(0, 0, 150, 44);
        button.titleLabel?.font = UIFont.systemFontOfSize(25);
        button.layer.masksToBounds = false;
        button.layer.cornerRadius = 10;
        button.layer.borderColor = UIColor.whiteColor().CGColor;
        button.layer.borderWidth = 1;
        button.backgroundColor = UIColor.clearColor();
        
        button.tintColor = UIColor.whiteColor();
        button.setTitle(title, forState: .Normal);
        
        button.addTarget(target, action: selector, forControlEvents: .TouchUpInside);
        let barItem = UIBarButtonItem(customView: button);
        
        return barItem;
        
    }



}
