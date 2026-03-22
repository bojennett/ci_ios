//
//  CIHomeViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIHomeViewController.h"
#import "CIVitalSignViewController.h"
#import "CIAppConfigurationViewController.h"
#import "FRHyperLabel.h"
#import "ProductInfoVC.h"

#import "CIAppliance-Swift.h"


#define NOTE_EXPANDED_NEXT_SESSION_BUTTON_FRAME CGRectMake(0, 0, 562, 150)
#define NOTE_EXPANDED_SESSIONS_BUTTON_FRAME CGRectMake(0, 170, 562, 100)
#define NOTE_EXPANDED_NOTE_VIEW_FRAME CGRectMake(580, 0, 340, 270)

#define NOTE_COLLAPSED_NEXT_SESSION_BUTTON_FRAME CGRectMake(0, 0, 924, 150)
#define NOTE_COLLAPSED_SESSIONS_BUTTON_FRAME CGRectMake(0, 170, 924, 100)
#define NOTE_COLLAPSED_NOTE_VIEW_FRAME CGRectMake(942, 0, 340, 270)

#define VITAL_BUTTON_FONT_SIZE          22
#define VITAL_BUTTON_SMALL_FONT_SIZE    18
#define VITAL_BUTTON_MAX_SPACE          28
#define VITAL_BUTTON_MIN_SPACE          12
#define DASHBOARD_ITEM_GAP              20


@interface CIHomeViewController (UI)

- (void) layoutDashboard;
- (void) refreshGreetingWithFirstName:(NSString*)firstName;
- (void) refreshCaringNoteUI;
- (void) configVitals;
- (void) configElements;

@end


@interface CIHomeViewController () <CIMainHeaderViewDelegate>
{
    CIMeasurementType _measurementType;
    int _dashboardFlags;

}

@property (weak, nonatomic) IBOutlet UIView *dashboardContainer;

@property (nonatomic, strong) IBOutlet UIView* caringNoteContainer;
@property (nonatomic, strong) IBOutlet CIMainHeaderView* headerView;

@property (nonatomic, strong) IBOutlet CIButton* nextHealthSessionButton;
@property (nonatomic, strong) IBOutlet CIButton* healthSessionsButton;
@property (nonatomic, strong) IBOutlet CIButton* nextHealthSessionButtonCollapse;
@property (nonatomic, strong) IBOutlet CIButton* healthSessionsButtonCollapse;

@property (strong, nonatomic) IBOutlet UIView *vitalButtonsView;
@property (nonatomic, strong) IBOutlet CIButton* browseLibraryButton;

@property (nonatomic, strong) IBOutlet UILabel* caringNoteTitleField;
@property (nonatomic, strong) IBOutlet UILabel* caringNoteTextField;
@property (nonatomic, strong) IBOutlet CIButton* caringNoteDismissButton;

@property (nonatomic, strong) IBOutlet UILabel* versionTextField;
@property (weak, nonatomic) IBOutlet FRHyperLabel *productInfoLbl;

@property(nonatomic,strong) NSString *sessionname;

@property(nonatomic,strong) UIAlertView* __block blockingHUD;


@end


@implementation CIHomeViewController

- (void) setCaringNote:(NSString *)caringNote
{
	_caringNote = [caringNote copy];

	[self refreshCaringNoteUI];
	if(caringNote)
		[CIAlertSoundPlayer play];
}

- (void) viewDidLoad
{
    [super viewDidLoad];
	
	[self setupNextHealthSessionButtons];

	/*
	 Let the presenter know that the view is loaded
	 */
	[self.homePresenter handleViewDidLoad];
	
	/*
	 Retrieve patient's name and refresh greeting label
	 */
	CIHomeViewController* __weak weakSelf = self;
	[self.homePresenter retrievePatient:
	 ^(Patient * _Nullable patient)
	{
		dispatch_async(dispatch_get_main_queue(),
					   ^
		{
			[weakSelf refreshGreetingWithFirstName:patient.firstName];
		});
	}];
	
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onDataUpdated:) name:NOTIFICATION_DATA_UPDATED object:nil];
    
    _headerView.delegate = self;
    
    _dashboardFlags = [CISettings dashboardFlags];
    [self configVitals];
	
#ifdef DEBUG
	//Frech Langauge Convert - Om Bhagwan
	UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
	//button.frame = CGRectMake(50.f, 100.f, 118.f, 40.f);
	//[button setTitle:NSLocalizedString(@"clean activation", nil) forState:UIControlStateNormal];
    
    //Localization Changes ---- Om Bhagwan
    NSString * language = [[NSLocale preferredLanguages] objectAtIndex:0];
    if ([language  isEqualToString:@"fr-US"] || [language isEqualToString:@"en-US"]) {
        button.frame = CGRectMake(27.f, 100.f, 260.f, 40.f);
    }
    else
    {
        button.frame = CGRectMake(42.f, 100.f, 260.f, 40.f);
    }
    [button setTitle:NSLocalizedString(@"activated. tap to decomission.", nil) forState:UIControlStateNormal];
	[button addTarget:self action:@selector(tmpOnCleanActivation) forControlEvents:UIControlEventTouchUpInside];
	[self.view addSubview:button];
#endif
    
   //Change For localization ------ Om Bhagwan
    [self SetHyperLinkOnLabel];
    [self SetForSessionName];
}

-(void)SetForSessionName
{
     NSString *language = [[NSLocale preferredLanguages] objectAtIndex:0];
    if ([language isEqualToString:@"fr-US"]) {
        if([[CISettings sessionName]  isEqual: @"Health Session"]) {
            self.sessionname = @"Séance de santé";
        }
    }
    else if ([language isEqualToString:@"en-US"] || [language isEqualToString:@"en-ES"]|| [language isEqualToString:@"en-GB"])
    {
        if([[CISettings sessionName]  isEqual: @"Health Session"]) {
            self.sessionname = @"Health Session";
        }
    }
    else{
        self.sessionname = @"Sesión de salud";
    }

}

- (void) setupNextHealthSessionButtons
{
    //Frech Langauge Convert - Om Bhagwan
	NSString* buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"My next %@\n is not yet scheduled.", nil), self.sessionname];
	CIButtonStyle newStyle = CIButtonStyleBlue;

	_nextHealthSessionButton.buttonStyle = newStyle;
	[_nextHealthSessionButton setTitle:buttonTitle forState:UIControlStateNormal];
	
	_nextHealthSessionButtonCollapse.buttonStyle = newStyle;
	[_nextHealthSessionButtonCollapse setTitle:buttonTitle forState:UIControlStateNormal];
}

//This is method for set Product Info button as hyperLink----- Om Bhagwan
-(void)SetHyperLinkOnLabel
{
    //Frech Langauge Convert - Om Bhagwan
    NSString *title = NSLocalizedString(@"Product Info", nil);
    NSString *confirmString =  NSLocalizedString(@"Product Info", nil);
    self.productInfoLbl.textColor = [UIColor blueColor];
    NSDictionary *attributes = @{NSForegroundColorAttributeName: [UIColor blueColor],NSFontAttributeName: [UIFont boldSystemFontOfSize:13]};
    self.productInfoLbl.attributedText = [[NSAttributedString alloc]initWithString:title attributes:attributes];
    
    void(^handler)(FRHyperLabel *label, NSString *substring) = ^(FRHyperLabel *label, NSString *substring){
        if ([title isEqualToString:confirmString])
        {
            //Here we will perform task which required
            
            ProductInfoVC *vc = [self.storyboard instantiateViewControllerWithIdentifier:@"ProductInfoVC"];
            [self.navigationController pushViewController:vc animated:YES];
            NSLog(@"Link Working Properly!!!!Yehhhhhh");
        }
    };
    
    //In this method my label look as hyperlink button.
    [self.productInfoLbl setLinksForSubstrings:@[NSLocalizedString(@"Product Info", nil)] withLinkHandler:handler];
    
}


- (void) viewWillAppear:(BOOL)animated
{
	CIAppDelegate* appDelegate = [CIAppDelegate sharedDelegate];
	appDelegate.homeScreenHasAppeared = YES;
    
    _dashboardFlags = [CISettings dashboardFlags];
	
	[self configElements];
	[self layoutDashboard];
	
	if (!UIAccessibilityIsGuidedAccessEnabled()) {
		[appDelegate activateGuidedAccess:YES];
	}
	
	[Flurry logEvent:@"Home_View"];
	
	CIApplianceManager* manager = [CIAppDelegate sharedDelegate].applianceManager;
	manager.isInitialized = YES;
	
	// As a failsafe, Do a quick check on the server in case we missed a push
	manager.tryDownloadReminders = YES;
	
	// Restore the root nav controller for Zoom SDK
	[[ZoomSDK sharedSDK] setZoomRootController:self.navigationController];
}

#ifdef DEBUG

- (void) tmpOnCleanActivation
{
	[[CIAppDelegate sharedDelegate].applianceManager handleDecommissionUploadingPendingItems:YES completion:NULL];
}

#endif

// Temporary function to turn off guided access so that we can exit the app for debug/dev purposes
- (IBAction)onTripleTap:(id)sender
{
    CIAppDelegate* appDelegate = [CIAppDelegate sharedDelegate];
    
    /*
     First, ask user for pin code
     */
    [appDelegate promptForConfigrationPasscodeWithCompletion:
     
     ^(BOOL success)
     {
         /*
          If pin code was keyed in correctly, exit the Single App mode
          */
         if(success)
         {
             // Turn off Single App Mode
             [appDelegate activateSingleAppMode:NO completion:
              ^()
              {
                  [appDelegate showGeneralAlert:nil withTitle:NSLocalizedString(@"Exited single access mode", nil)];
              }];
         }
     }];
}

- (void) onDataUpdated:(NSNotification*)notification
{
    // Just to be safe, defer UI update just a little to ensure background processes have had a chance to settle.
	dispatch_async(dispatch_get_main_queue(), ^{

		[self configElements];
		[self configVitals];
	});
}

- (IBAction) onCaringNoteDismissed:(id)sender
{
	/*
	 Let the presenter know that the user is dismissed the note. The presenter may setup the next note in response (if it's exist)
	 */
	[self.homePresenter dismissCurrentCaringNote];
}

- (void) onVitalButtonClicked:(id)sender
{
    UIButton* button = sender;
    _measurementType = button.tag;
    [self performSegueWithIdentifier:@"ShowAdHocVitalView" sender:self];
}

- (BOOL) shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(id)sender
{
	if ([identifier isEqualToString:@"BrowseLibrary"]) {
		if (![CIAppDelegate sharedDelegate].isConnectionAvailable) {
			[[CIAppDelegate sharedDelegate] showGeneralAlert:MESSAGE_NO_INTERNET withTitle:TITLE_NO_NETWORK];
			return NO;
		}
	}
	
	return YES;
}

- (void) prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
	if([segue.identifier isEqualToString:@"ShowAdHocVitalView"]){
		CIVitalSignViewController* des = (CIVitalSignViewController*)[segue destinationViewController];
		des.measurementType = _measurementType;
	}
}

- (IBAction)onNextHealthSessionButtonClicked:(id)sender
{
    CIApplianceManager* manager = [[CIAppDelegate sharedDelegate] applianceManager];
    
    // WCJ HHM659
    if (manager.isReadyForSession == NO){
        
        if (_blockingHUD == nil) {
            _blockingHUD = [[UIAlertView alloc] initWithTitle:nil message:NSLocalizedString(@"Synchronizing data...", nil) delegate:nil cancelButtonTitle:nil otherButtonTitles:nil];
            [_blockingHUD show];
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(synchronizationComplete) name:@"SYNCHRONIZATION_IS_COMPLETE" object:nil];
        }
        return;
    }
    
    if([sender isEnabled]){
        [sender setEnabled:NO];
        [[CIAppDelegate sharedDelegate] tryStartHealthSession:
         ^
        {
            [sender setEnabled:YES];
        }];
    }else{
        printf("Not Enable");
    }
}


- (void) synchronizationComplete{
    [_blockingHUD dismissWithClickedButtonIndex:0 animated:YES];
    _blockingHUD = nil;
}


//- (IBAction)onNextHealthSessionButtonClicked:(id)sender
//{
//    [sender setEnabled:NO];
//    
//    [[CIAppDelegate sharedDelegate] tryStartHealthSession:
//     ^
//     {
//         [sender setEnabled:YES];
//     }];
//}

#pragma mark - CIMainHeaderViewDelegate

- (void) mainHeaderViewDidHomeButtonPressed
{
    [self.navigationController popViewControllerAnimated:YES];
}

- (void) mainHeaderViewDidLogoTapped
{
    // Show passcode screen and prompt for four digit customer provider number.
    [[CIAppDelegate sharedDelegate] promptForConfigrationPasscodeWithCompletion:^(BOOL success) {
        if (success) {
            [CIAppDelegate sharedDelegate].isReconfigurationMode = YES;
            CIAppConfigurationViewController* vc = (CIAppConfigurationViewController*)[[UIStoryboard storyboardWithName:@"Main" bundle:nil] instantiateViewControllerWithIdentifier:@"CIAppConfigurationViewController"];
            
            self.navigationController.viewControllers = [NSArray arrayWithObjects:vc, nil];
        }
    }];
}

- (void) dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end

#pragma mark - State Restoration

@implementation CIHomeViewController (StateRestoration)

- (void) encodeRestorableStateWithCoder:(NSCoder *)coder
{
	[super encodeRestorableStateWithCoder:coder];
	[coder encodeObject:self.caringNote forKey:@"caringNote"];
}

- (void) decodeRestorableStateWithCoder:(NSCoder *)coder
{
	[super decodeRestorableStateWithCoder:coder];
	self.caringNote = [coder decodeObjectForKey:@"caringNote"];
}

@end

#pragma mark - UI

@implementation CIHomeViewController (UI)

- (void) layoutDashboard
{
	CGFloat totalHeight = _dashboardContainer.frame.size.height;
	CGFloat totalVisibleItemsHeight = 0;
	int numVisibleItems = 0;
	
	if (!(_nextHealthSessionButton.isHidden && _nextHealthSessionButtonCollapse.isHidden)) {
		totalVisibleItemsHeight += _nextHealthSessionButton.frame.size.height;
		numVisibleItems++;
	}
	
	if (!(_healthSessionsButton.isHidden && _healthSessionsButtonCollapse.isHidden)) {
		totalVisibleItemsHeight += _healthSessionsButton.frame.size.height;
		numVisibleItems++;
	}
	
	if (!_vitalButtonsView.isHidden) {
		totalVisibleItemsHeight += _vitalButtonsView.frame.size.height;
		numVisibleItems++;
	}
	
	if (!_browseLibraryButton.isHidden) {
		totalVisibleItemsHeight += _browseLibraryButton.frame.size.height;
		numVisibleItems++;
	}
	
	if (numVisibleItems > 1) {
		totalVisibleItemsHeight += DASHBOARD_ITEM_GAP * (numVisibleItems - 1);
	}
	
	CGFloat top = (totalHeight - totalVisibleItemsHeight) / 2;
	CGFloat caringNoteBottom = 0;
	if (!(_nextHealthSessionButton.isHidden && _nextHealthSessionButtonCollapse.isHidden)) {
		[self setViewVertPos:_nextHealthSessionButton y:top];
		[self setViewVertPos:_nextHealthSessionButtonCollapse y:top];
		top += _nextHealthSessionButton.frame.size.height;
		caringNoteBottom = top;
		top += DASHBOARD_ITEM_GAP;
	}
	
	if (!(_healthSessionsButton.isHidden && _healthSessionsButtonCollapse.isHidden)) {
		[self setViewVertPos:_healthSessionsButton y:top];
		[self setViewVertPos:_healthSessionsButtonCollapse y:top];
		top += _healthSessionsButton.frame.size.height;
		caringNoteBottom = top;
		top += DASHBOARD_ITEM_GAP;
	}
	
	if (!_vitalButtonsView.isHidden) {
		[self setViewVertPos:_vitalButtonsView y:top];
		top += _vitalButtonsView.frame.size.height + DASHBOARD_ITEM_GAP;
	}
	
	if (!_browseLibraryButton.isHidden) {
		[self setViewVertPos:_browseLibraryButton y:top];
		//top += _browseLibraryButton.frame.size.height + gap;
	}
	
	if (caringNoteBottom > 0) {
		[self setViewVertPos:_caringNoteContainer y:caringNoteBottom - _caringNoteContainer.frame.size.height];
	}
}

- (void) setViewVertPos:(UIView*)view y:(CGFloat)y
{
	CGFloat height = view.frame.size.height;
	if (y < DASHBOARD_ITEM_GAP) {
		// Reduce the height of this item to fit with y set to 0.
		height += (y - DASHBOARD_ITEM_GAP);
		y = DASHBOARD_ITEM_GAP;
	}
	view.frame = CGRectMake(view.frame.origin.x, y, view.frame.size.width, height);
}

- (void) configElements
{
	CIApplianceManager* manager = [CIAppDelegate sharedDelegate].applianceManager;
	CIConnectionInfo *info = [manager getConnectionInfo];
	
	//NSString *sessionName = [CISettings sessionName];
    //Frech Langauge Convert - Om Bhagwan
	NSString *title = [NSString stringWithFormat:NSLocalizedString(@"View My Upcoming %@s", nil), self.sessionname];
	[_healthSessionsButton setTitle:title forState:UIControlStateNormal];
	[_healthSessionsButtonCollapse setTitle:title forState:UIControlStateNormal];
	[_browseLibraryButton setTitle:[CISettings libraryButtonTitle] forState:UIControlStateNormal];
	
	[self refreshGreetingWithFirstName:info.patient.firstName];
	
	self.headerView.showHomeIcon = NO;
	
	[self configNextHealthSessionButton];
	
	[self configNoteElements];
	
	if (SETTINGS_SHOW_LIBRARY(_dashboardFlags)) {
		_browseLibraryButton.hidden = NO;
		_browseLibraryButton.buttonStyle = CIButtonStyleGreen;
	}
	else {
		_browseLibraryButton.hidden = YES;
	}
	
	self.versionTextField.text = [CIUniversal longVersion];
	
	// Temporary function to turn off guided access so that we can exit the app for debug/dev purposes
	// Three taps on the home screen header will turn off guided access.
	[_versionTextField setUserInteractionEnabled:YES];
	UITapGestureRecognizer* tripleTapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTripleTap:)];
	tripleTapGestureRecognizer.numberOfTapsRequired = 3;
	[_versionTextField addGestureRecognizer:tripleTapGestureRecognizer];
}

- (void) refreshGreetingWithFirstName:(NSString*)firstName
{
	NSMutableString* greeting = [NSMutableString stringWithFormat:@"%@", [self getGreetingString]];
	
	if(firstName)
		[greeting appendFormat:@", %@", firstName];
	else
		[greeting appendFormat:@"!"];
	
	self.headerView.greeting = greeting;
}

- (NSString*) getGreetingString
{
	NSDate* now = [NSDate date];
	
	NSCalendar* calendar = [NSCalendar currentCalendar];
	
	NSDateComponents* dc = [calendar components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:now];
	
	NSDate* begin = [calendar dateFromComponents:dc]; //00:00
	NSDate* noon = [begin dateByAddingTimeInterval:60*60*12];
	NSDate* pm6 = [begin dateByAddingTimeInterval:60*60*18];
	//NSDate* end = [begin dateByAddingTimeInterval:60*60*24];
	
	NSString* greeting = nil;
	if(([begin compare:now] == NSOrderedAscending || [begin compare:now] == NSOrderedSame)
	   && [now compare:noon] == NSOrderedAscending){
        //Frech Langauge Convert - Om Bhagwan
		greeting = NSLocalizedString(@"Good Morning", nil);
	}
	else if(([noon compare:now] == NSOrderedAscending || [noon compare:now] == NSOrderedSame)
			&& [now compare: pm6] == NSOrderedAscending){
        //Frech Langauge Convert - Om Bhagwan
		greeting = NSLocalizedString(@"Good Afternoon", nil);
	}
	else{
        //Frech Langauge Convert - Om Bhagwan
		greeting = NSLocalizedString(@"Good Evening", nil);
	}
	
	return greeting;
}

- (void) configNextHealthSessionButton
{
	CIHomeViewController* __weak weakSelf = self;
	CIHealthSessionManager* sessionManager = CIHealthSessionManager.sharedManager;
	
	[sessionManager getNextAvailableHealthSession:
	 ^(CIHealthSession* session)
	{
		NSAssert([NSThread isMainThread], @"Must be the main thread");
		
		/*
		 Config the button
		 */
		CIHomeViewController* strongSelf = weakSelf;
		if(strongSelf)
			[strongSelf configNextButtonWithHealthSession:session];
		
		if(!session)
		{
			/*
			 Try to generate a session...
			 */
			[sessionManager updateCalendarEventOccurrences:
			 ^(NSArray<CICalendarEventOccurrence*>* occurrences)
			 {
				 CIHealthSession* session = occurrences.firstObject.healthSessions.firstObject;
				 if(session)
				 {
					 /*
					  Re-config the button
					  */
					 CIHomeViewController* strongSelf = weakSelf;
					 if(strongSelf)
						 [strongSelf configNextButtonWithHealthSession:session];
				 }
			 }];
            

		}
        
        //If that is not available check if there is a default session
        if(![session availableNow])
        {
        [sessionManager getDefaultHealthSession:^(CIDefaultSession *defaultsession)
         {
             [sessionManager updatealldefaultsessions];
             NSAssert([NSThread isMainThread], @"Must be the main thread");
             /*
              Config the button
              */
             CIHomeViewController* strongSelf = weakSelf;
             if(strongSelf)
                 [strongSelf configureDefaultHealthSession:defaultsession];
             
         }];
        }
	}];
    
}

-(void) configureDefaultHealthSession:(CIDefaultSession *)defaultSession
{
        CIDefaultSession* Session = nil; // TODO
        
        BOOL hasSession = defaultSession != nil;
        
        // TODO: Only recurring CalendarItems have a start date...
        BOOL isDue = hasSession;
        
        CIButton* button = _nextHealthSessionButton;
        CIButton* button1 = _nextHealthSessionButtonCollapse;
        
        NSString* buttonTitle = nil;
        NSString *sessionName = defaultSession.name;
        if(isDue){
            //Frech Langauge Convert - Om Bhagwan
            buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"Start My Default Session %@ Now", nil), sessionName];
        }
        else
        {
            if(hasSession)
            {
                //Frech Langauge Convert - Om Bhagwan
                buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"My next %@ will be\n available now", nil),
                               sessionName];
            }
        }

    if (buttonTitle.length > 0) {
        CIButtonStyle newStyle = (isDue || defaultSession != nil) ? CIButtonStyleOrange : CIButtonStyleBlue;
        button.buttonStyle = newStyle;
        [button setTitle:buttonTitle forState:UIControlStateNormal];
        
        button1.buttonStyle = newStyle;
        [button1 setTitle:buttonTitle forState:UIControlStateNormal];
        
        [button setNeedsDisplay];
        [button1 setNeedsDisplay];

    }

}

- (void) configNextButtonWithHealthSession:(CIHealthSession*)session
{
	CIHealthSession* defaultSession = nil; // TODO
	
	BOOL hasSession = session != nil;
	
	// TODO: Only recurring CalendarItems have a start date...
	BOOL isDue = hasSession && [session availableNow];
	
	CIButton* button = _nextHealthSessionButton;
	CIButton* button1 = _nextHealthSessionButtonCollapse;
	
	NSString* buttonTitle = nil;
	//NSString *sessionName = [CISettings sessionName];
	if(isDue){
        //Frech Langauge Convert - Om Bhagwan
		buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"Start My %@ Now", nil), self.sessionname];
	}
	else
	{
		if(hasSession && SETTINGS_SHOW_SESSION_START_TIME([CISettings dashboardFlags]))
		{
            //Frech Langauge Convert - Om Bhagwan
			buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"My next %@ will be\n available at %@", nil),
						   self.sessionname, [NSDate shortTimeStringFromDate:session.calendarItem.scheduleDate]];
		}
		else
		{
            //Frech Langauge Convert - Om Bhagwan
			buttonTitle = [NSString stringWithFormat:NSLocalizedString(@"My next %@\n is not yet scheduled.", nil), self.sessionname];
		}
	}
	
	//    CIButtonStyle oldStyle = button.buttonStyle;
	CIButtonStyle newStyle = (isDue || defaultSession != nil) ? CIButtonStyleOrange : CIButtonStyleBlue;
	button.buttonStyle = newStyle;
	[button setTitle:buttonTitle forState:UIControlStateNormal];
	
	button1.buttonStyle = newStyle;
	[button1 setTitle:buttonTitle forState:UIControlStateNormal];
	
	[button setNeedsDisplay];
	[button1 setNeedsDisplay];
}

- (void) configVitals
{
	if (!SETTINGS_SHOW_MEASUREMENTS(_dashboardFlags)) {
		_vitalButtonsView.hidden = YES;
		return;
	}

	for (UIView * subview in _vitalButtonsView.subviews){
		
		[subview removeFromSuperview];
		
	}
	
	_vitalButtonsView.hidden = NO;
	
	int optionsWeight = [CISettings getVitalOptions:CIMeasurementTypeWeight];
	int optionsBP = [CISettings getVitalOptions:CIMeasurementTypeBloodPressure];
	int optionsGlucose = [CISettings getVitalOptions:CIMeasurementTypeBloodSugar];
	int optionsOxygen = [CISettings getVitalOptions:CIMeasurementTypeOxygen];
	int optionsTemp = [CISettings getVitalOptions:CIMeasurementTypeTemperature];
	int optionsPeakFlow = [CISettings getVitalOptions:CIMeasurementTypePeakFlow];
	int optionsPedometer = [CISettings getVitalOptions:CIMeasurementTypePedometer];
	
	int numButtons = 0;
	
	BOOL showPedometer = false;
	
	if (optionsWeight != CIVitalOptionsNone)
		numButtons++;
	if (optionsBP != CIVitalOptionsNone)
		numButtons++;
	if (optionsGlucose != CIVitalOptionsNone)
		numButtons++;
	if (optionsOxygen != CIVitalOptionsNone)
		numButtons++;
	if (optionsTemp != CIVitalOptionsNone)
		numButtons++;
	if (optionsPeakFlow != CIVitalOptionsNone)
		numButtons++;
	if (optionsPedometer != CIVitalOptionsNone && numButtons < 6){
		numButtons++;
		showPedometer = true;
	}

	if (numButtons < 1)
		return; // No buttons

	int numSpaces = numButtons - 1;
	
	CGFloat height = _vitalButtonsView.frame.size.height;
	CGFloat space = (numButtons < 6) ? VITAL_BUTTON_MAX_SPACE : VITAL_BUTTON_MIN_SPACE;
	CGFloat width = (_vitalButtonsView.frame.size.width - space * (CGFloat)numSpaces) / (CGFloat)numButtons;
	CGFloat x = 0;
	CGFloat fontSize = (numButtons < 6) ? VITAL_BUTTON_FONT_SIZE : VITAL_BUTTON_SMALL_FONT_SIZE;
	
	CIMultiTextButton* btn;
	
	if (optionsWeight != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Weight", nil) fontSize:fontSize image:[UIImage imageNamed:@"Weight.png"] target:self tag:CIMeasurementTypeWeight action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsBP != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Blood Pressure", nil) fontSize:fontSize image:[UIImage imageNamed:@"BloodPressure.png"] target:self tag:CIMeasurementTypeBloodPressure action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsGlucose != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Blood Sugar", nil) fontSize:fontSize image:[UIImage imageNamed:@"BloodSugar.png"] target:self tag:CIMeasurementTypeBloodSugar action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsOxygen != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Oxygen %", nil) fontSize:fontSize image:[UIImage imageNamed:@"Oxygen.png"] target:self tag:CIMeasurementTypeOxygen action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsTemp != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Temperature", nil) fontSize:fontSize image:[UIImage imageNamed:@"Temperature.png"] target:self tag:CIMeasurementTypeTemperature action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsPeakFlow != CIVitalOptionsNone) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Spirometer", nil) fontSize:fontSize image:[UIImage imageNamed:@"PeakFlow.png"] target:self tag:CIMeasurementTypePeakFlow action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
	
	if (optionsPedometer != CIVitalOptionsNone && showPedometer) {
        //Frech Langauge Convert - Om Bhagwan
		btn = [self makeVitalsButton:CGRectMake(x, 0, width, height) title:NSLocalizedString(@"Pedometer", nil) fontSize:fontSize image:[UIImage imageNamed:@"PedometerIcon.png"] target:self tag:CIMeasurementTypePedometer action:@selector(onVitalButtonClicked:)];
		[_vitalButtonsView addSubview:btn];
		x += width + space;
	}
}

- (CIMultiTextButton*)makeVitalsButton:(CGRect)frame title:(NSString*)title fontSize:(CGFloat)fontSize image:(UIImage*)image target:(NSObject*)target tag:(CIMeasurementType)tag action:(SEL)action
{
	CIMultiTextButton* button = [[CIMultiTextButton alloc] initWithFrame:frame];
	[button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
	button.buttonStyle = CIButtonStyleBlue;
	[button setTitle:title forState:UIControlStateNormal];
	[button.titleLabel setFont:[UIFont boldSystemFontOfSize:fontSize]];
	[button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
	button.icon = image;
    //Frech Langauge Convert - Om Bhagwan
	button.bottomText =NSLocalizedString(@"VIEW >", nil);
	button.tag = tag;
	
	return button;
}



- (void) refreshCaringNoteUI
{
	if(self.caringNote != nil)
	{
        //Frech Langauge Convert - Om Bhagwan
        _caringNoteTitleField.text = NSLocalizedString(@"Caring Note", nil);
		_caringNoteTextField.frame = CGRectMake(20, 51, 412, 143);
		_caringNoteTextField.text = self.caringNote;
		[_caringNoteTextField sizeToFit];
		
		// See if new text box height overlaps the Dismiss button.
		if ((_caringNoteTextField.frame.origin.y + _caringNoteTextField.frame.size.height) >=
			_caringNoteDismissButton.frame.origin.y)
		{
			// Set the text box height so that it is just above the button and let the text auto-shrink to fit.
			_caringNoteTextField.frame = CGRectMake(20, 51, 412, _caringNoteDismissButton.frame.origin.y - _caringNoteTextField.frame.origin.y);
		}
	}
	
	[self configNoteElements];
}

- (void) configNoteElements
{
	BOOL expand = self.caringNote != nil;
	
	if (SETTINGS_SHOW_UPCOMING_SESSIONS(_dashboardFlags)) {
		_healthSessionsButton.hidden = expand;
		_healthSessionsButtonCollapse.hidden = !expand;
	}
	else {
		_healthSessionsButton.hidden = YES;
		_healthSessionsButtonCollapse.hidden = YES;
	}
	_nextHealthSessionButton.hidden = expand;
	_nextHealthSessionButtonCollapse.hidden = !expand;
	
	_caringNoteContainer.hidden = !expand;
}

@end
