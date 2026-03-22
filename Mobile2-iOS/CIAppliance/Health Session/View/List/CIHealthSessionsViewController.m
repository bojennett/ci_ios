//
//  CIHealthSessionsViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIHealthSessionsViewController.h"
#import <QuartzCore/QuartzCore.h>

#import "CIAppliance-Swift.h"


#define OCCURRENCES_CAPACITY		5


@interface CIHealthSessionsViewController ()//<NSFetchedResultsControllerDelegate>
//@property (nonatomic, retain) NSFetchedResultsController* fetchedResultController;

@property(nonatomic, copy) NSArray* calendarEventOccurrences;
@property(nonatomic,strong) NSString *sessionName;

@end


@implementation CIHealthSessionsViewController

#pragma mark - Initialization

- (void) awakeFromNib
{
	[super awakeFromNib];

	[self updateModelAndRefreshUI];
	
	NSNotificationCenter* notificationCenter = [NSNotificationCenter defaultCenter];
	[notificationCenter addObserver:self selector:@selector(onDataChanged) name:NOTIFICATION_DATA_UPDATED object:nil];
}

- (void) dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Events

- (void) onDataChanged
{
	[self updateModelAndRefreshUI];
}

#pragma mark - UI

- (void) viewDidLoad
{
    [super viewDidLoad];
	
    
//	self.fetchedResultController = [CIHealthSessionManager healthSessionFetchedResultsController];
//    self.fetchedResultController.delegate = self;
//    [self.fetchedResultController performFetch:nil];
    
    [self SetForSessionName];
    [self configureUI];
}


-(void)SetForSessionName
{
    NSString *language = [[NSLocale preferredLanguages] objectAtIndex:0];

    
    if ([language isEqualToString:@"fr-US"]) {
        if([[CISettings sessionName]  isEqual: @"Health Session"]) {
            self.sessionName = @"Séance de santé";
        }
    }
    else if ([language isEqualToString:@"en-US"] || [language isEqualToString:@"en-ES"]|| [language isEqualToString:@"en-GB"])
    {
        if([[CISettings sessionName]  isEqual: @"Health Session"]) {
            self.sessionName = @"Health Session";
        }
    }
    else{
             self.sessionName = @"Sesión de salud";
        }

}


- (void) configureUI
{
	self.headerView.title = [NSString stringWithFormat:NSLocalizedString(@"Upcoming %@s", nil), self.sessionName];
	
	[self.tableBaseView.layer setBorderWidth:0.5];
	[self.tableBaseView.layer setCornerRadius:5.0];
	[self.tableBaseView.layer setBorderColor:[UIColor lightGrayColor].CGColor];
	
	UIImage *img = [UIImage imageNamed:@"ListBackground.png"];
	UIImageView *imageView = [[UIImageView alloc] initWithImage:img];
	[imageView setFrame:self.tableBaseView.bounds];
	[self.tableBaseView addSubview:imageView ];
	[self.tableBaseView sendSubviewToBack:imageView];
}

- (void) viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self logNavigationEvent:@"Upcoming_Sessions"];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger count = self.calendarEventOccurrences.count;
    
    if(count == 0){
        tableView.backgroundView = [self blankBackgroundView:tableView];
        tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    }
    else{
        tableView.backgroundView = nil;
        tableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
    }
    
    if(count > 5)
        count = 5;
    
    return count;
}

- (UIView*) blankBackgroundView:(UITableView*)tableView
{
    CGRect frame = tableView.frame;
    CGFloat tw = frame.size.width;
    CGFloat th = frame.size.height;
    
    UIView* bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tw, th)];
    
    CGFloat w = tw * 3/4;
    CGFloat h = 200;
    
    UILabel* backgroundLabel = [[UILabel alloc] initWithFrame:CGRectMake((tw - w)/2, (th - h)/2, w, h)];
    backgroundLabel.text = [NSString stringWithFormat:NSLocalizedString(@"My upcoming %@s have not yet been scheduled.", nil), self.sessionName];
    backgroundLabel.lineBreakMode = NSLineBreakByWordWrapping;
    backgroundLabel.numberOfLines = 0;
    backgroundLabel.font = [UIFont systemFontOfSize:35];
    backgroundLabel.textAlignment = NSTextAlignmentCenter;
    backgroundLabel.minimumScaleFactor = 0.5;
    backgroundLabel.adjustsFontSizeToFitWidth = YES;
    [backgroundLabel setTextColor:[UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]];
    [bgView addSubview:backgroundLabel];
    
    return bgView;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"SessionCell";
    
    CICalendarEventOccurrence  *calItem = [self.calendarEventOccurrences objectAtIndex:indexPath.row];
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier forIndexPath:indexPath];
    
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    [cell setBackgroundColor:[UIColor clearColor]];
    
    UILabel *nameLabel = (UILabel *)[cell viewWithTag:301];
    [nameLabel setText:calItem.name];
    
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setTimeZone:[NSTimeZone localTimeZone]];
    [formatter setDateFormat:@"MMM dd, h:mm a"];
    NSString *dateStr = [formatter stringFromDate:calItem.scheduleDate];

    // TODO: Change the way to get date format.
    NSDateFormatter *dayFormatter = [[NSDateFormatter alloc] init];
	dayFormatter.timeZone = [NSTimeZone defaultTimeZone];
    [dayFormatter setDateFormat:@"MM/dd/yy"];
    NSString *dayStr = [dayFormatter stringFromDate:calItem.scheduleDate];
    NSString *todayStr = [dayFormatter stringFromDate:[NSDate date]];
    NSString *tomorrowStr = [dayFormatter stringFromDate:[NSDate dateWithTimeIntervalSinceNow:24*60*60]];
    
    //Frech Lanaguge Convert - Om Bhagwan
    NSString * preferredLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
    
    if ([dayStr isEqualToString:todayStr]) {
        //Check For English Lagauage or Frech Langauge ---- Om Bhagwan
        if ([preferredLanguage  isEqual: @"fr-US"])
        {
            dateStr = [dateStr substringWithRange:NSMakeRange(8, dateStr.length-8)];
            
        }
        else
        {
            dateStr = [dateStr substringWithRange:NSMakeRange(6, dateStr.length-6)];
        }
       
        dateStr = [dateStr stringByReplacingOccurrencesOfString:@"," withString:NSLocalizedString(@"Today at",nil)];
        
    } else if ([dayStr isEqualToString:tomorrowStr]) {
        if ([preferredLanguage  isEqual: @"fr-US"])
        {
            dateStr = [dateStr substringWithRange:NSMakeRange(8, dateStr.length-8)];
        }
        else
        {
            dateStr = [dateStr substringWithRange:NSMakeRange(6, dateStr.length-6)];
        }
        dateStr = [dateStr stringByReplacingOccurrencesOfString:@"," withString:NSLocalizedString(@"Tomorrow at",nil)];
        
    } else{
        dateStr = [dateStr stringByReplacingOccurrencesOfString:@"," withString:NSLocalizedString(@" at",nil)];
    }
   
    UILabel *dateLabel = (UILabel *)[cell viewWithTag:302];
    [dateLabel setText:dateStr];
    return cell;
}

- (UIView*) tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}

//- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller
//{
//	[self.fetchedResultController performFetch:nil];
//    [self.tableView reloadData];
//}

#pragma mark - Utilities

- (void) updateModelAndRefreshUI
{
	CIHealthSessionsViewController* __weak weakSelf = self;
	
	[self retrieveCalendarEventOccurrences:
	 ^
	{
		/*
		 This handler can be called multiple times (two)
		 */
		CIHealthSessionsViewController* __strong strongSelf = weakSelf;
		if(strongSelf)
		{
			if(strongSelf.isViewLoaded)
				[strongSelf.tableView reloadData];
		}
	}];
}

- (void) retrieveCalendarEventOccurrences:(void(^)())retrieveHandler
{
	CIHealthSessionsViewController* __weak weakSelf = self;

	CIHealthSessionManager* manager = [CIHealthSessionManager sharedManager];
	[manager getUpcomingCalendarEventOccurrences:
	 ^(NSArray<CICalendarEventOccurrence*>* occurrences)
	{
		NSAssert([NSThread isMainThread], @"Must be the main thread");
	
		/*
		 Update and notify the receiver
		 */
		CIHealthSessionsViewController* __strong strongSelf = weakSelf;
		if(strongSelf)
			strongSelf.calendarEventOccurrences = occurrences;
		retrieveHandler();
		
		/*
		 If the capacity isn't achieved, try to generate additional occurrences
		 */
		if(occurrences.count < OCCURRENCES_CAPACITY)
		{
			[manager updateCalendarEventOccurrences:
			 ^(NSArray<CICalendarEventOccurrence*>* occurrences)
			{
				NSAssert([NSThread isMainThread], @"must be the main thread");
				
				/*
				 Update and notify the receiver
				 */
				CIHealthSessionsViewController* __strong strongSelf = weakSelf;
				if(strongSelf)
					strongSelf.calendarEventOccurrences = occurrences;
				retrieveHandler();
			}];
		}
	}];
    
}

@end
