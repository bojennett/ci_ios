//
//  CIHealthSessionMultiChoiceViewController.swift
//  CIAppliance
//
//  Created by Vikrant Raghu on 1/27/17.
//  Copyright © 2017 OdysseyInc, LLC. All rights reserved.
//

import UIKit

class CIHealthSessionMultiChoiceViewController: CIHealthSessionBaseViewController, UITableViewDataSource , UITableViewDelegate {

    @IBOutlet weak var QuestionLabel: UILabel!
    @IBOutlet weak var answersTableview: UITableView!
    @IBOutlet weak var nextButton: CIButton!

    var selectedIndexPaths = NSMutableSet()

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshUI()
        // Do any additional setup after loading the view.
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    private func refreshUI() {
        
        guard isViewLoaded() else {
            return
        }
        
        let question = interactor?.getCurrentQuestion()
        QuestionLabel.text = CIHealthSessionMultiChoiceDataManager.sharedDataManager.returnQuestionText(question!)
    }
    
    private func adjustTableHeight(){
        let question = interactor?.getCurrentQuestion()
        _ = CIHealthSessionMultiChoiceDataManager.sharedDataManager.returntotalchoices(question!)
        self.answersTableview.frame.size = CGSizeMake(self.answersTableview.frame.size.width,2.0*40.0)
        answersTableview.reloadData()
        answersTableview.layoutIfNeeded()
        var contentSizeTemp = answersTableview.contentSize
        contentSizeTemp.height = 80.0
        answersTableview.contentSize = contentSizeTemp
    }
    
    override func updateViewConstraints() {
        super.updateViewConstraints()
    }

    @IBAction func nextButtonSelected(sender: AnyObject) {
        interactor?.next(CIHealthSessionMultiChoiceDataManager.sharedDataManager.proceedWithhealthSession((interactor?.getCurrentQuestion())!)!)
    }
    
    func numberOfSectionsInTableView(tableView: UITableView) -> Int {
        let question = interactor?.getCurrentQuestion()
        return CIHealthSessionMultiChoiceDataManager.sharedDataManager.returntotalchoices(question!)

    }
    
    func tableView(tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(tableView: UITableView, cellForRowAtIndexPath indexPath: NSIndexPath) -> UITableViewCell {
        
        let question = interactor?.getCurrentQuestion()
        let answers = CIHealthSessionMultiChoiceDataManager.sharedDataManager.Choiceanswers(question!)
        let cell = tableView.dequeueReusableCellWithIdentifier("ChoiceCell", forIndexPath: indexPath) as UITableViewCell
        cell.textLabel?.font = UIFont.systemFontOfSize(18)
        cell.textLabel?.text = answers[indexPath.section]
        cell.layer.borderWidth = 1.0;
        cell.layer.borderColor = UIColor.init(red: 0.0, green:122.0/255.0, blue: 1.0, alpha: 1.0).CGColor;
        cell.contentView.backgroundColor = UIColor.clearColor()
        cell.layer.cornerRadius = 10
        cell.layer.masksToBounds = true

        //cell.selectionStyle = UITableViewCellSelectionStyle.None

        configure(cell, forRowAtIndexPath: indexPath)

        let cellLabel = UILabel(frame: CGRectMake(cell.frame.width - 400, 10, 100.0, 60))
        cellLabel.textColor = UIColor.blackColor()
        cellLabel.font = UIFont.init(name: "Helvetica", size: 24)//set font here

        return cell
    }
    
    
    func tableView(tableView: UITableView, didSelectRowAtIndexPath indexPath: NSIndexPath) {
      
        let cell = tableView.cellForRowAtIndexPath(indexPath)!
        let question = interactor?.getCurrentQuestion()
        let answers = CIHealthSessionMultiChoiceDataManager.sharedDataManager.Choiceanswers(question!)
        
        if selectedIndexPaths.containsObject(indexPath) {
            // deselect
            selectedIndexPaths.removeObject(indexPath)
            if CIHealthSessionMultiChoiceDataManager.sharedDataManager.checkDuplicate(passedValue: answers[indexPath.section]) == true{
                }
        }
        else {
            // select
            selectedIndexPaths.addObject(indexPath)
            CIHealthSessionMultiChoiceDataManager.sharedDataManager.TrackSelection(passedValue: answers[indexPath.section])

        }
        configure(cell, forRowAtIndexPath: indexPath)
        
        if CIHealthSessionMultiChoiceDataManager.sharedDataManager.multiselectAnswers() > 0 {
            self.nextButton.enabled = true
        }
        else{
            self.nextButton.enabled = false
        }

        tableView.deselectRowAtIndexPath(indexPath, animated: true)
    }
    
    func configure(cell: UITableViewCell, forRowAtIndexPath indexPath: NSIndexPath) {
      
        let question = interactor?.getCurrentQuestion()
        let answers = CIHealthSessionMultiChoiceDataManager.sharedDataManager.Choiceanswers(question!)
 
        if selectedIndexPaths.containsObject(indexPath) {
              cell.imageView?.image = UIImage.init(named: "mobile_check_005.png")
        }else {
               //cell.imageView?.image = nil
              cell.imageView?.image = UIImage.init(named: "mobile_check_clr_005")
        }
    }
    
    func tableView(tableView: UITableView, heightForRowAtIndexPath indexPath: NSIndexPath) -> CGFloat {
        return 80.0
    }
    
    func tableView(tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
       
        let whiteRoundedView : UIView = UIView(frame: CGRectMake(0, 0,/*tableView.frame.size.height - 1,*/ self.answersTableview.frame.size.width, 20))
        whiteRoundedView.layer.backgroundColor = CGColorCreate(CGColorSpaceCreateDeviceRGB(), [1.0, 1.0, 1.0, 0.8])
        whiteRoundedView.layer.masksToBounds = false
        whiteRoundedView.layer.cornerRadius = 2.0
        if (section == 0) {
            return UIView.init(frame: CGRectZero)
        }
        else{
            return whiteRoundedView
        }
    }
    

}
