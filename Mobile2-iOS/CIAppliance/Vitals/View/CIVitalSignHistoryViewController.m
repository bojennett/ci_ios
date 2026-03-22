//
//  CIVitalSignHistoryViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CIVitalSignHistoryViewController.h"
#import <QuartzCore/QuartzCore.h>
#import "CIAppDelegate.h"
#import "UOMHelper.h"
#import "CIAppliance-Swift.h"


#define LINE_BLUE_COLOR [CPTColor colorWithComponentRed:48.0/255 green:115.0/255 blue:169.0/255 alpha:1]

#define LINE_GREEN_COLOR [CPTColor colorWithComponentRed:127.0/255 green:171.0/255 blue:114.0/255 alpha:1]

#define LINE_GRAY_COLOR [CPTColor colorWithComponentRed:1 green:0.5 blue:42.0/255 alpha:1]

#define LINE_RED_COLOR [CPTColor colorWithComponentRed:1.0 green:0.37 blue:0.32 alpha:1.0]

#define PLOT_GRAY_COLOR [CPTColor colorWithComponentRed:0.33 green:0.33 blue:0.33 alpha:1]

#define LINE_WIDTH 2.0
#define PLOT_RANGE_GAP 5


typedef enum {
    DisplayTypeChart,
    DisplayTypeList
}DisplayType;

@interface CIVitalSignHistoryViewController ()<NSFetchedResultsControllerDelegate, CPTPlotDataSource, CPTPlotSpaceDelegate>
{
    CPTXYGraph *graph;
    NSDecimalNumber *_lastX;
    NSDecimalNumber *_lastY;
    NSDateFormatter* timeFormatter;
    
    int uomIndex;
}

@property (nonatomic, retain) NSFetchedResultsController* fetchedResultController;
@end

@implementation CIVitalSignHistoryViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    // WCJ
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            uomIndex = [UOMHelper getDefaultUOMIndexForKey:UOM_USERDEFAULT_KEY_WEIGHT];
            break;
        case CIMeasurementTypeBloodSugar:
            uomIndex = [UOMHelper getDefaultUOMIndexForKey:UOM_USERDEFAULT_KEY_GLUCOSE];
            break;
        case CIMeasurementTypeTemperature:
            uomIndex = [UOMHelper getDefaultUOMIndexForKey:UOM_USERDEFAULT_KEY_TEMP];
            break;
        case CIMeasurementTypePeakFlow:
        case CIMeasurementTypeOxygen:
        case CIMeasurementTypeBloodPressure:
        case CIMeasurementTypePedometer:
            uomIndex = 0;
            break;
        default:
            break;
    }
    
    [self.tableViewContainer.layer setBorderWidth:0.5];
    [self.tableViewContainer.layer setCornerRadius:5.0];
    [self.tableViewContainer.layer setBorderColor:[UIColor lightGrayColor].CGColor];
    
    UIImage *img = [UIImage imageNamed:@"ListBackground.png"];
    UIImageView *imageView = [[UIImageView alloc] initWithImage:img];
    [imageView setFrame:self.tableViewContainer.bounds];
    [self.tableViewContainer addSubview:imageView ];
    [self.tableViewContainer sendSubviewToBack:imageView ];
    
    // Setup display type segemented
    [self configDisplayTypeSegemented];
    
    // Update views by measurement type
    [self updateViews];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            [self logNavigationEvent:@"View_Weight_History"];
            break;
        case CIMeasurementTypeBloodPressure:
            [self logNavigationEvent:@"View_Blood_Pressure_History"];
            break;
        case CIMeasurementTypeBloodSugar:
            [self logNavigationEvent:@"View_Blood_Sugar_History"];
            break;
        case CIMeasurementTypeOxygen:
            [self logNavigationEvent:@"View_Oxygen_History"];
            break;
        case CIMeasurementTypeTemperature:
            [self logNavigationEvent:@"View_Temperature_History"];
            break;
        case CIMeasurementTypePeakFlow:
            [self logNavigationEvent:@"View_Peak_Flow_History"];
            break;
        case CIMeasurementTypePedometer:
            [self logNavigationEvent:@"View_Pedometer_History"];
            break;
        default:
            break;
    }
    
    _lastY = _lastY = nil;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (NSArray*) measurements
{
    NSMutableArray *returnArray = [[NSMutableArray alloc]init];
    NSArray *measurementsArray = [self.fetchedResultController fetchedObjects];
    
    for (CIMeasurement *meas in measurementsArray) {
        
        NSSet* values = meas.values;
        
        CIMeasurementValue *value = [values anyObject];
        if (value.value.intValue < -1){
            continue;
        }else{
            [returnArray addObject:meas];
        }

    }
    
    return (NSArray *)returnArray;//[self.fetchedResultController fetchedObjects];
}

- (NSString*) title
{
    NSString* title = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            title = NSLocalizedString(@"Weight History", nil);
            break;
        case CIMeasurementTypeBloodPressure:
            title = NSLocalizedString(@"Blood Pressure History", nil);
            break;
        case CIMeasurementTypeBloodSugar:
            title = NSLocalizedString(@"Blood Sugar History", nil);
            break;
        case CIMeasurementTypeOxygen:
            title = NSLocalizedString(@"Oxygen % History", nil);
            break;
        case CIMeasurementTypeTemperature:
            title = NSLocalizedString(@"Temperature History", nil);
            break;
        case CIMeasurementTypePeakFlow:
            title = NSLocalizedString(@"Spirometry History", nil);
            break;
        case CIMeasurementTypePedometer:
            title = NSLocalizedString(@"Pedometer History", nil);
            break;
        default:
            break;
    }

    return title;
}

- (NSArray*) plotIdentifers
{
    NSArray* identifiers = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
            identifiers = @[@"Weight"];
            break;
        case CIMeasurementTypeBloodPressure:
            identifiers = @[@"Systolic", @"Diastolic", @"Pulse"];
            break;
        case CIMeasurementTypeBloodSugar:
            identifiers = @[@"Blood Sugar"];
            break;
        case CIMeasurementTypeOxygen:
            identifiers = @[@"Oxygen %", @"Pulse"];
            break;
        case CIMeasurementTypeTemperature:
            identifiers = @[@"Temperature"];
            break;
        case CIMeasurementTypePeakFlow:
            identifiers = @[@"Peak Flow",@"FEV1",@"FVC",@"FEV1/FVC"];
            break;
        case CIMeasurementTypePedometer:
            identifiers = @[@"Walking Steps",@"Running Steps"];
            break;
        default:
            break;
    }
    
    return identifiers;
}

- (void) configDisplayTypeSegemented
{
    UIImage* chartImage = [UIImage imageNamed:@"GraphIcon"];
    UIImage* listImage = [UIImage imageNamed:@"BarIcon"];
    
    [self.displayingToggleButton setTintColor:[UIColor whiteColor]];
    [self.displayingToggleButton setImage:listImage forState:UIControlStateNormal];
    [self.displayingToggleButton setImage:chartImage forState:UIControlStateSelected];
    [self.displayingToggleButton setTitle:NSLocalizedString(@"List", nil) forState:UIControlStateNormal];
    [self.displayingToggleButton setTitle:NSLocalizedString(@"Chart", nil) forState:UIControlStateSelected];

    [self.displayingToggleButton addTarget:self action:@selector(onDisplayingToggleButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
}

#pragma mark - table
- (NSString*) headerLabel
{
    NSString* label = nil;
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        {
            //label = NSLocalizedString(@"WEIGHT (Lbs)", nil);
            NSString* str = (uomIndex == UOM_DEFAULT_UOM) ? NSLocalizedString(@"WEIGHT (Lbs)", nil) : NSLocalizedString(@"WEIGHT (Kg)", nil);
            label = str;
            break;
        }
        case CIMeasurementTypeBloodPressure:
            label = NSLocalizedString(@"SYSTOLIC/DIASTOLIC (mmHg)", nil);
            break;
        case CIMeasurementTypeBloodSugar:
        {
            //label = NSLocalizedString(@"BLOOD SUGAR (mg/dL)", nil);
            NSString* str = (uomIndex == UOM_DEFAULT_UOM) ? NSLocalizedString(@"BLOOD SUGAR (mg/dL)", nil) : NSLocalizedString(@"BLOOD SUGAR (mmol/L)", nil);
            label = str;
            break;
        }
        case CIMeasurementTypeOxygen:
            label = NSLocalizedString(@"OXYGEN % ", nil);
            break;
        case CIMeasurementTypeTemperature:
        {
            //label = NSLocalizedString(@"TEMPERATURE (°F)", nil);
            NSString* str = (uomIndex == UOM_DEFAULT_UOM) ? NSLocalizedString(@"TEMPERATURE (°F)", nil) : NSLocalizedString(@"TEMPERATURE (°C)", nil);
            label = str;
            break;
        }
        case CIMeasurementTypePeakFlow:
            label = NSLocalizedString(@"PEAK FLOW (L/min)", nil);
            break;
        case CIMeasurementTypePedometer:
            label = NSLocalizedString(@"Pedometer (steps/day)", nil);
            break;
        default:
            break;
    }
    
    return label;
}

- (NSString*) valueForMeasurement:(CIMeasurement*)measurement
{
    NSString* label = nil;

	NSSet* values = measurement.values;
    
    CIMeasurementValue *value = [values anyObject];

    if (value.value.intValue < -1)
    {
        label = @"NR";
        return label;
    }

	
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        {
            CIMeasurementValue* value = [values anyObject];
            
            //double weightValue = [UOMHelper convertWeightValueToUOM:value.value unitIndex:uomIndex];
            //label = [NSString stringWithFormat:@"%.1f", weightValue];
            label = [UOMHelper convertWeightValueToString:value.value];
        }
            break;
        case CIMeasurementTypeBloodPressure:
        {
            CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeSystolic]]] anyObject];
            CIMeasurementValue* value2 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeDiastolic]]] anyObject];
            
            label = [NSString stringWithFormat:@"%ld/%ld", (long)[value1.value integerValue], (long)[value2.value integerValue]];
        }
            break;
        case CIMeasurementTypeBloodSugar:
        {
            CIMeasurementValue* value = [values anyObject];
            
            //double glucoseValue = [UOMHelper convertGlucoseValueToUOM:value.value unitIndex:uomIndex];
            //label = [NSString stringWithFormat:@"%ld", [[NSNumber numberWithDouble:glucoseValue] longValue]];
            label = [UOMHelper convertGlucoseValueToString:value.value];
        }
            break;
        case CIMeasurementTypeOxygen:
        {
            CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeOxygen]]] anyObject];
            label = [NSString stringWithFormat:@"%.1f", [value.value doubleValue]];
        }
            break;
        case CIMeasurementTypeTemperature:
        {
            CIMeasurementValue* value = [values anyObject];
            
            //double tmpValue = [UOMHelper convertTemperatureValueToUOM:value.value unitIndex:uomIndex];
            //label = [NSString stringWithFormat:@"%.1f", tmpValue];
            label = [UOMHelper convertTemperatureValueToString:value.value];
        }
            break;
        case CIMeasurementTypePeakFlow:
        {
            CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePeakExp]]] anyObject];
            
            if (value1.value.doubleValue == 0){
                label = @"--";
            }
            else{
                label = [NSString stringWithFormat:@"%.0f", [value1.value doubleValue]];
            }
            
        }
            break;
        case CIMeasurementTypePedometer:
        {
            CIMeasurementValue* value1 = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeWalkingSteps]]] anyObject];
            
            label = [NSString stringWithFormat:@"%i", [value1.value intValue]];
        }
            break;
        default:
            break;
    }
    
    return label;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger count = [self measurements].count;
    
    if(count == 0){
        tableView.backgroundView = [self blankBackgroundView:tableView];
        tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    }
    else{
        tableView.backgroundView = nil;
        tableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
    }
    
    return count;
}

- (UIView*) blankBackgroundView:(UITableView*)tableView
{
    CGRect frame = tableView.frame;
    CGFloat tw = frame.size.width;
    CGFloat th = frame.size.height;
    
    UIView* bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tw, th)];
    
    CGFloat w = tw * 2/3;
    CGFloat h = 100;
    
    UILabel* backgroundLabel = [[UILabel alloc] initWithFrame:CGRectMake((tw - w)/2, (th - h)/2, w, h)];
    backgroundLabel.text = NSLocalizedString(@"No Reading.", nil);
    backgroundLabel.lineBreakMode = NSLineBreakByWordWrapping;
    backgroundLabel.numberOfLines = 0;
    backgroundLabel.font = [UIFont systemFontOfSize:35];
    backgroundLabel.textAlignment = NSTextAlignmentCenter;
    [backgroundLabel setTextColor:[UIColor colorWithRed:0.33 green:0.33 blue:0.33 alpha:1]];
    [bgView addSubview:backgroundLabel];
    
    return bgView;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"MeasurementCell";
    static NSString *Cell3Identifier = @"Measurement3Cell";
    static NSString *Cell5Identifier = @"Measurement5Cell";
    
    BOOL col3 = self.measurementType == CIMeasurementTypeOxygen || self.measurementType == CIMeasurementTypeBloodPressure || _measurementType == CIMeasurementTypePedometer;
    BOOL col5 = _measurementType == CIMeasurementTypePeakFlow;
    
    NSString* identifier = col3 ? Cell3Identifier : CellIdentifier;
    
    
    identifier = col5 ? Cell5Identifier : identifier;
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier forIndexPath:indexPath];
    
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    
    [cell setBackgroundColor:[UIColor clearColor]];
    
    [self configureCell:cell atIndexPath:indexPath];
    
    return cell;
}

- (void) configureCell:(UITableViewCell*)cell atIndexPath:(NSIndexPath*)indexPath
{
    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.
    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
    
    
    NSInteger count = [self measurements].count;
    CIMeasurement *measurement= [[self measurements] objectAtIndex:count - 1 - indexPath.row];
    
    UILabel *valueLabel =  (UILabel *)[cell viewWithTag:202];
    [valueLabel setText: [self valueForMeasurement:measurement]];
    
    UILabel *dateLabel   = (UILabel *)[cell viewWithTag:201];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];

    if([countryCode isEqualToString:@"ES"])
    {
        [formatter setDateFormat:@"dd/MM/yyyy h:mm a"];
    }
    else
    {
       [formatter setDateFormat:@"MM/dd/yyyy h:mm a"];
    }
    

    NSString *dateStr = [formatter stringFromDate:measurement.dateCaptured];
    [dateLabel setText:dateStr];
    
    BOOL col3 = (_measurementType == CIMeasurementTypeOxygen ||
                 _measurementType == CIMeasurementTypeBloodPressure ||
                 _measurementType == CIMeasurementTypePedometer);
    
    BOOL col5 = (_measurementType == CIMeasurementTypePeakFlow);
    
    
    if(col3){
        UILabel *pulseLabel =  (UILabel *)[cell viewWithTag:203];
		NSSet* values = measurement.values;
		
        if (_measurementType == CIMeasurementTypePeakFlow) {
            CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeForcedExp]]] anyObject];
            
            if (value.value.doubleValue < 0) {
                [pulseLabel setText:@"--"];
            }
            else{
                [pulseLabel setText: [NSString stringWithFormat:@"%.2F", [value.value doubleValue]]];}
        }else if (_measurementType == CIMeasurementTypePedometer) {
            CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeRunningSteps]]] anyObject];
            if (value.value.doubleValue < 0) {
                [pulseLabel setText:@"NR"];
            }
            else{
                [pulseLabel setText: [NSString stringWithFormat:@"%i", [value.value intValue]]];}
        }
        else {
            // BP and Oxygen - Pulse value (optional in manual entry)
            CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePulse]]] anyObject];
        
            int bpm = [value.value integerValue];
            if (bpm >= MIN_BPM) {
                [pulseLabel setText: [NSString stringWithFormat:@"%d", bpm]];
            }
            else {
                [pulseLabel setText: LABEL_NO_READING];
            }
        }
    }else if(col5){
        UILabel *fev1Label =  (UILabel *)[cell viewWithTag:203];
        UILabel *fvcLabel =  (UILabel *)[cell viewWithTag:204];
        UILabel *ratioLabel =  (UILabel *)[cell viewWithTag:205];
        NSSet* values = measurement.values;
        
        if (_measurementType == CIMeasurementTypePeakFlow) {
            CIMeasurementValue* fevValue = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeForcedExp]]] anyObject];
            CIMeasurementValue* fvcValue = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeForcedVitalCap]]] anyObject];
            CIMeasurementValue* ratioValue = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeFEV1Ratio]]] anyObject];
            
            if (fevValue.value.doubleValue < 0) {
                [fev1Label setText:@"--"];
            }
            else if (fevValue.value.doubleValue == 0){
                 [fev1Label setText:@"--"];
            }
            else{
                [fev1Label setText: [NSString stringWithFormat:@"%.2F", [fevValue.value doubleValue]]];
            }
            if (fvcValue.value.doubleValue < 0) {
                [fvcLabel setText:@"--"];
            }
            else if (fvcValue.value.doubleValue == 0){
                [fvcLabel setText:@"--"];
            }
            else{
                [fvcLabel setText: [NSString stringWithFormat:@"%.2F", [fvcValue.value doubleValue]]];
                
            }
            if (ratioValue.value.doubleValue < 0) {
                [ratioLabel setText:@"--"];
            }
            else if (ratioValue.value.doubleValue == 0.00) {
                [ratioLabel setText:@"--"];
            }
            
            else{
                [ratioLabel setText: [NSString stringWithFormat:@"%.2F", [ratioValue.value doubleValue]]];
                
            }
            
        }
        
    }
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    CGFloat cellHeight = 45.0;
    
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.frame.size.width, cellHeight)];
    [view setBackgroundColor:TABLE_HEADER_COLOR];
    
    UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(0.0,0.0,tableView.frame.size.width/2,cellHeight)];
    [dateLabel setText:NSLocalizedString(@"DATE & TIME", nil)];
    [dateLabel setTextAlignment:NSTextAlignmentCenter];
    [dateLabel setTextColor:[UIColor whiteColor]];
    [dateLabel setFont:[UIFont systemFontOfSize:14.0]];
    [view addSubview:dateLabel];
    
    
    if (self.measurementType == CIMeasurementTypeBloodPressure || self.measurementType == CIMeasurementTypeOxygen || self.measurementType == CIMeasurementTypePedometer) {
        UILabel *valueLabel = [[UILabel alloc]initWithFrame:CGRectMake(tableView.frame.size.width/2,0.0,tableView.frame.size.width/4,cellHeight)];
        [valueLabel setText:[self headerLabel]];
        [valueLabel setTextAlignment:NSTextAlignmentCenter];
        [valueLabel setTextColor:[UIColor whiteColor]];
        [valueLabel setFont:[UIFont systemFontOfSize:14.0]];
        [view addSubview:valueLabel];
        
        UILabel *pulseLabel = [[UILabel alloc]initWithFrame:CGRectMake(tableView.frame.size.width*3/4,0.0,tableView.frame.size.width/4,cellHeight)];
        [pulseLabel setText: (_measurementType == CIMeasurementTypePedometer) ? NSLocalizedString(@"Running (steps/day)", nil) : NSLocalizedString(@"PULSE (BPM)", nil)];
        [pulseLabel setTextAlignment:NSTextAlignmentCenter];
        [pulseLabel setTextColor:[UIColor whiteColor]];
        [pulseLabel setFont:[UIFont systemFontOfSize:14.0]];
        [view addSubview:pulseLabel];
    }else if( _measurementType == CIMeasurementTypePeakFlow){
        
        CGFloat width = ((tableView.frame.size.width - dateLabel.frame.size.width)/4) + 20;
        
        UILabel *LMinLabel = [[UILabel alloc]initWithFrame:CGRectMake(400 + 50 - ((width+25)/2),0.0,width+25,cellHeight)];
        [LMinLabel setText:[self headerLabel]];
        [LMinLabel setTextAlignment:NSTextAlignmentCenter];
        [LMinLabel setTextColor:[UIColor whiteColor]];
        [LMinLabel setFont:[UIFont systemFontOfSize:16.0]];
        [view addSubview:LMinLabel];
        
        UILabel *fev1Label = [[UILabel alloc]initWithFrame:CGRectMake(525 + 50 - (width/2),0.0,width,cellHeight)];
        [fev1Label setText:NSLocalizedString(@"FEV1 (L)", nil)];
        [fev1Label setTextAlignment:NSTextAlignmentCenter];
        [fev1Label setTextColor:[UIColor whiteColor]];
        [fev1Label setFont:[UIFont systemFontOfSize:16.0]];
        [view addSubview:fev1Label];
        
        UILabel *fvcLabel = [[UILabel alloc]initWithFrame:CGRectMake(650 + 50 - (width/2),0.0,width,cellHeight)];
        [fvcLabel setText:NSLocalizedString(@"FVC (L)", nil)];
        [fvcLabel setTextAlignment:NSTextAlignmentCenter];
        [fvcLabel setTextColor:[UIColor whiteColor]];
        [fvcLabel setFont:[UIFont systemFontOfSize:16.0]];
        [view addSubview:fvcLabel];
        
        UILabel *ratioLabel = [[UILabel alloc]initWithFrame:CGRectMake(775 + 50 - (width/2),0.0,width,cellHeight)];
        [ratioLabel setText:NSLocalizedString(@"FEV1/FVC (%)", nil)];
        [ratioLabel setTextAlignment:NSTextAlignmentCenter];
        [ratioLabel setTextColor:[UIColor whiteColor]];
        [ratioLabel setFont:[UIFont systemFontOfSize:16.0]];
        [view addSubview:ratioLabel];
    }
    else {
        UILabel *valueLabel = [[UILabel alloc]initWithFrame:CGRectMake(tableView.frame.size.width/2,0.0,tableView.frame.size.width/2,cellHeight)];
        [valueLabel setText:[self headerLabel]];
        [valueLabel setTextAlignment:NSTextAlignmentCenter];
        [valueLabel setTextColor:[UIColor whiteColor]];
        [valueLabel setFont:[UIFont systemFontOfSize:16.0]];
        [view addSubview:valueLabel];
    }
    
    return view;
}

#pragma mark - fetchedResultsController delegate

- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller
{
    [self updateViews];
}

#pragma mark - Core Plot
- (void) updateViews
{
    self.headerView.title = [self title];
    
    self.fetchedResultController = [[[CIAppDelegate sharedDelegate] applianceManager] measurementFetchedResultsControllerByType:self.measurementType];
    
    self.fetchedResultController.delegate = self;
    [self.fetchedResultController performFetch:nil];
    
    if(!self.displayingToggleButton.selected){
        [self reloadChart];
        [self.tableViewContainer setHidden:YES];
        [self.chartViewContainer setHidden:NO];
    }
    else{
        [self.tableView reloadData];
        [self.tableViewContainer setHidden:NO];
        [self.chartViewContainer setHidden:YES];
    }
}

- (void) reloadChart
{
    if ( !graph ) {
        graph = [[CPTXYGraph alloc] initWithFrame:CGRectZero];
        CPTTheme *theme = [CPTTheme themeNamed:kCPTPlainWhiteTheme];
        [graph applyTheme:theme];
        
        graph.paddingTop    = 0.0;
        graph.paddingBottom = 0.0;
        graph.paddingLeft   = 0.0;
        graph.paddingRight  = 0.0;
        
        graph.plotAreaFrame.paddingTop = 10;
        graph.plotAreaFrame.paddingRight = 50;
        graph.plotAreaFrame.paddingBottom = 50;
        graph.plotAreaFrame.paddingLeft = 80;
        
        // Set the border style
        CPTMutableLineStyle *borderLineStyle = [CPTMutableLineStyle lineStyle];
        borderLineStyle.lineWidth = 2.0f;
        borderLineStyle.lineColor = [CPTColor clearColor];
        graph.plotAreaFrame.borderLineStyle = borderLineStyle;
        
        [self configPlotGraph];
    }
    
    self.chartViewContainer.hostedGraph = graph;
    
    CPTXYPlotSpace *plotSpace = (CPTXYPlotSpace *)graph.defaultPlotSpace;
    
    //NSLog(@"high = %@, low = %@, length = %@", high, low, length);
    plotSpace.xRange = [self xRange];
    
    CPTPlotRange* yRange = [self yRange];
    plotSpace.yRange = yRange;
    
    // Axes
    CPTXYAxisSet *axisSet = (CPTXYAxisSet *)graph.axisSet;
    
    CPTXYAxis *x = axisSet.xAxis;
    x.axisLineStyle = [self plotLineStyle];
    x.orthogonalCoordinateDecimal = yRange.location;
    
    x.labelingPolicy = CPTAxisLabelingPolicyNone;
    x.majorTickLocations = [NSSet setWithArray: [self xMajorTickLocations]];
    
    x.axisLabels = [self xAxisLabels];
    x.labelOffset = 5.0f;
    
    x.majorTickLineStyle = [self plotLineStyle];;
    x.majorTickLength = 4.0f;
    x.tickDirection = CPTSignNone;
    
    
    CPTXYAxis *y  = axisSet.yAxis;
    y.labelingPolicy = CPTAxisLabelingPolicyAutomatic;
    y.axisLineStyle = [self plotLineStyle];
    y.majorIntervalLength         = [self yMajorIntervalLength];
    y.majorTickLineStyle          = [self plotLineStyle];
    y.minorTicksPerInterval       = 4;
    y.minorTickLineStyle          = nil;
    y.orthogonalCoordinateDecimal = CPTDecimalFromInteger(0);
    y.alternatingBandFills        = [NSArray arrayWithObjects:[[CPTColor whiteColor] colorWithAlphaComponent:0.1], [NSNull null], nil];
    y.title = [self yAxisTitle];
    y.titleOffset = 50;
    y.labelTextStyle = [self plotTextStyle];
    y.titleTextStyle = [self plotTextStyle];
    
    // Grid line
    CPTMutableLineStyle *gridLineStyle = [CPTMutableLineStyle lineStyle];
    gridLineStyle.lineWidth = 0.5f;
    gridLineStyle.lineColor = [CPTColor grayColor];
    gridLineStyle.dashPattern = @[@3, @3, @3];
    
    y.majorGridLineStyle = gridLineStyle;
    
    [graph reloadData];
}

- (void) configPlotGraph
{
    NSArray* identifiers = [self plotIdentifers];
    // Plot 1
    CPTScatterPlot *dataSourceLinePlot = [[CPTScatterPlot alloc] initWithFrame:graph.bounds];
    dataSourceLinePlot.identifier = [identifiers firstObject];
    dataSourceLinePlot.title = NSLocalizedString([identifiers firstObject], nil);
    
    CPTMutableLineStyle *lineStyle = [dataSourceLinePlot.dataLineStyle mutableCopy];
    lineStyle.lineWidth              = LINE_WIDTH;
    lineStyle.lineColor              = LINE_BLUE_COLOR;
    dataSourceLinePlot.dataLineStyle = lineStyle;
    
    
    CPTPlotSymbol* symbol = [CPTPlotSymbol ellipsePlotSymbol];
    symbol.fill = [CPTFill fillWithColor:[CPTColor whiteColor]];
    symbol.lineStyle = lineStyle;
    symbol.size = CGSizeMake(symbol.size.width * 2, symbol.size.height * 2);
    dataSourceLinePlot.plotSymbol = symbol;
    
    dataSourceLinePlot.dataSource = self;
    [graph addPlot:dataSourceLinePlot];
    
    
    // Plot2
    if(_measurementType == CIMeasurementTypeBloodPressure || _measurementType == CIMeasurementTypeOxygen || _measurementType == CIMeasurementTypePeakFlow || _measurementType == CIMeasurementTypePedometer)
    {
        CPTScatterPlot *dataSourceLinePlot1 = [[CPTScatterPlot alloc] initWithFrame:graph.bounds];
        dataSourceLinePlot1.identifier = [identifiers objectAtIndex:1];
        dataSourceLinePlot1.title = NSLocalizedString([identifiers objectAtIndex:1], nil);
        
        CPTMutableLineStyle *lineStyle1 = [dataSourceLinePlot.dataLineStyle mutableCopy];
        lineStyle1.lineWidth              = LINE_WIDTH;
        lineStyle1.lineColor              = LINE_GREEN_COLOR;
        dataSourceLinePlot1.dataLineStyle = lineStyle1;
        
        CPTPlotSymbol* symbol1 = [CPTPlotSymbol trianglePlotSymbol];
        symbol1.fill = [CPTFill fillWithColor:[CPTColor whiteColor]];
        symbol1.lineStyle = lineStyle1;
        symbol1.size = CGSizeMake(symbol1.size.width * 2, symbol1.size.height * 2);
        dataSourceLinePlot1.plotSymbol = symbol1;
        
        dataSourceLinePlot1.dataSource = self;
        
        [graph addPlot:dataSourceLinePlot1];
    }
    
    // Plot3
    if(_measurementType == CIMeasurementTypeBloodPressure || _measurementType == CIMeasurementTypePeakFlow){
        CPTScatterPlot *dataSourceLinePlot1 = [[CPTScatterPlot alloc] initWithFrame:graph.bounds];
        dataSourceLinePlot1.identifier = [identifiers objectAtIndex:2];
        dataSourceLinePlot1.title = NSLocalizedString([identifiers objectAtIndex:2], nil);
        
        CPTMutableLineStyle *lineStyle1 = [dataSourceLinePlot.dataLineStyle mutableCopy];
        lineStyle1.lineWidth              = LINE_WIDTH;
        lineStyle1.lineColor              = LINE_GRAY_COLOR;
        dataSourceLinePlot1.dataLineStyle = lineStyle1;
        
        CPTPlotSymbol* symbol1 = [CPTPlotSymbol rectanglePlotSymbol];
        symbol1.fill = [CPTFill fillWithColor:[CPTColor whiteColor]];
        symbol1.lineStyle = lineStyle1;
        symbol1.size = CGSizeMake(symbol1.size.width * 2, symbol1.size.height * 2);
        dataSourceLinePlot1.plotSymbol = symbol1;
        
        dataSourceLinePlot1.dataSource = self;
        
        [graph addPlot:dataSourceLinePlot1];
    }
    
    //Plot 4
    if(_measurementType == CIMeasurementTypePeakFlow){
        CPTScatterPlot *dataSourceLinePlot1 = [[CPTScatterPlot alloc] initWithFrame:graph.bounds];
        dataSourceLinePlot1.identifier = [identifiers lastObject];
        dataSourceLinePlot1.title = NSLocalizedString([identifiers lastObject], nil);
        
        CPTMutableLineStyle *lineStyle1 = [dataSourceLinePlot.dataLineStyle mutableCopy];
        lineStyle1.lineWidth              = LINE_WIDTH;
        lineStyle1.lineColor              = LINE_RED_COLOR;
        dataSourceLinePlot1.dataLineStyle = lineStyle1;
        
        CPTPlotSymbol* symbol1 = [CPTPlotSymbol hexagonPlotSymbol];
        symbol1.fill = [CPTFill fillWithColor:[CPTColor whiteColor]];
        symbol1.lineStyle = lineStyle1;
        symbol1.size = CGSizeMake(symbol1.size.width * 2, symbol1.size.height * 2);
        dataSourceLinePlot1.plotSymbol = symbol1;
        
        dataSourceLinePlot1.dataSource = self;
        
        [graph addPlot:dataSourceLinePlot1];
    }
    
    if(_measurementType == CIMeasurementTypeBloodPressure || _measurementType == CIMeasurementTypeOxygen || _measurementType == CIMeasurementTypePeakFlow || _measurementType == CIMeasurementTypePedometer)
    {
        CPTLegend* legend = [CPTLegend legendWithGraph:graph];
        
        legend.numberOfRows = 1;
        legend.textStyle = [self plotTextStyle];
        graph.legend = legend;
        graph.legendDisplacement = CGPointMake(-250, 520);
        
    }
}

- (CPTPlotRange*) xRange
{
    NSInteger totalDays = [self dataTotalDays];
    
    CPTPlotRange* range = nil;
    
    if(totalDays == 1) // one day mode
    {
        range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(24 + 2)];
    }
    else if(totalDays <= 7) // week mode
    {
        range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(7 + 2)];
    }
    else{
        range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(totalDays + 2)];
    }
    
    return range;
}

- (NSInteger) dataTotalDays
{
    NSInteger days = DEFAULT_DATA_EXPIRED_DAYS;
    
    NSArray* measurements = [self measurements];
    NSInteger count = measurements.count;
    
    if(count > 0){
        
        NSCalendar* calendar = [NSCalendar currentCalendar];

        NSDate* firstDate = [[measurements firstObject] dateCaptured];
        NSDateComponents *comps = [calendar components:NSCalendarUnitDay | NSCalendarUnitMonth | NSCalendarUnitYear fromDate:firstDate];
        firstDate = [calendar dateFromComponents:comps];
        
        NSDate* lastDate = [[measurements lastObject] dateCaptured];
        comps = [calendar components:NSCalendarUnitDay | NSCalendarUnitMonth | NSCalendarUnitYear fromDate:lastDate];
        lastDate = [calendar dateFromComponents:comps];

        days = [lastDate timeIntervalSinceDate:firstDate]/(60*60*24) + 1;
    }
    
    return days;
}

- (CPTPlotRange*) yRange
{
    CPTPlotRange* range = nil;
    
    NSArray* minMax = [self getMinMaxValues];
    
    if(minMax){
        double low = [[minMax firstObject] doubleValue];
        double high = [[minMax lastObject] doubleValue];
        double length = high - low;
        
        range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble([[minMax firstObject] doubleValue] - PLOT_RANGE_GAP) length:CPTDecimalFromUnsignedInteger(length + PLOT_RANGE_GAP * 2)];
    }
    else{
        switch (_measurementType) {
            case CIMeasurementTypeWeight:
                // WCJ
                //range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(300.0)];
                if (uomIndex == UOM_DEFAULT_UOM){
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(300.0)];
                } else {
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(150.0)];
                }
                break;
            case CIMeasurementTypeBloodPressure:
                range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(50.0) length:CPTDecimalFromUnsignedInteger(100.0)];
                break;
            case CIMeasurementTypeBloodSugar:
                // WCJ
                //range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(150.0)];
                if (uomIndex == UOM_DEFAULT_UOM){
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(150.0)];
                } else {
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(25.0)];
                }
                break;
            case CIMeasurementTypeOxygen:
                range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(0.0) length:CPTDecimalFromUnsignedInteger(100.0)];
                break;
            case CIMeasurementTypeTemperature:
                // WCJ
                //range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(MIN_TEMP_F) length:CPTDecimalFromUnsignedInteger(MAX_TEMP_F)];
                if (uomIndex == UOM_DEFAULT_UOM){
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(MIN_TEMP_F) length:CPTDecimalFromUnsignedInteger(MAX_TEMP_F)];
                } else {
                    range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(30.0) length:CPTDecimalFromUnsignedInteger(50.0)];
                }
                break;
            case CIMeasurementTypePeakFlow:
                range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(MIN_LMIN_PEF) length:CPTDecimalFromUnsignedInteger(MAX_LMIN_PEF)];
                break;
            case CIMeasurementTypePedometer:
                range = [CPTPlotRange plotRangeWithLocation:CPTDecimalFromDouble(MIN_WALK_STEPS) length:CPTDecimalFromUnsignedInteger(MAX_WALK_STEPS)];
                break;
            default:
                break;
        }
    }
    
    return range;
}
                                                                                                              
-(NSDecimalNumber *)numberForPlot:(CPTPlot *)plot field:(NSUInteger)fieldEnum recordIndex:(NSUInteger)index
{
    NSDecimalNumber* num = nil;
    
    DLog(@"plot: %@", plot.title);
    
    NSDecimalNumber *yNum = [self yNumberForPlot:plot field:fieldEnum recordIndex:index];
    if ( fieldEnum == CPTScatterPlotFieldX ) {
        if (yNum) {
            num = (NSDecimalNumber *)[NSDecimalNumber numberWithDouble:[self xOffsetSinceFirstDayWithIndex:index] + 1];
        }
        else {
            num = _lastX;
        }
        if ([plot.title isEqualToString:@"Pulse"]) {
            _lastX = num;
        }
    }
    else if ( fieldEnum == CPTScatterPlotFieldY ) {
        if (yNum) {
            num = yNum;
        }
        else {
            num = _lastY;
        }
        if ([plot.title isEqualToString:@"Pulse"]) {
            _lastY = num;
        }
    }
    
    return num;
}

- (double) xOffsetSinceFirstDayWithIndex:(NSUInteger)index
{
    NSDate* firstDate = [[[self measurements] firstObject] dateCaptured];
    NSCalendar* calendar = [NSCalendar currentCalendar];
    NSDateComponents* comps = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:firstDate];
    
    firstDate = [calendar dateFromComponents:comps];
    
    NSDate* curDate = [[[self measurements] objectAtIndex:index] dateCaptured];
    
    double offset = 0;
    
    NSInteger days = [self dataTotalDays];
    
    if(days == 1) // One day mode
    {
        offset = ((double)[curDate timeIntervalSinceDate:firstDate])/(60*60);
    }
    else{
        offset = ((double)[curDate timeIntervalSinceDate:firstDate])/(60*60*24);
    }
    
    return offset;
}

-(NSDecimalNumber *) yNumberForPlot:(CPTPlot *)plot field:(NSUInteger)fieldEnum recordIndex:(NSUInteger)index
{
    NSDecimalNumber* num = nil;
    
    CIMeasurement* measurement = [[self measurements] objectAtIndex:index];
	NSSet* values = measurement.values;
    
    switch (_measurementType) {
//        case CIMeasurementTypeWeight:
//        case CIMeasurementTypeBloodSugar:
//        case CIMeasurementTypeTemperature:
//        {
//            CIMeasurementValue* value = [values anyObject];
//            
//            num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
//        }
//            break;
            
        case CIMeasurementTypeWeight:
        {
            CIMeasurementValue* value = [values anyObject];
            
//            num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            
            double newValue = [UOMHelper convertWeightValueToUOM:value.value unitIndex:uomIndex];
            num = (NSDecimalNumber *)[NSDecimalNumber numberWithDouble:newValue];
            break;
        }
            
        case CIMeasurementTypeBloodSugar:
        {
            CIMeasurementValue* value = [values anyObject];
            
//            num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            
            double newValue = [UOMHelper convertGlucoseValueToUOM:value.value unitIndex:uomIndex];
            num = (NSDecimalNumber *)[NSDecimalNumber numberWithDouble:newValue];
            break;
        }
            
        case CIMeasurementTypeTemperature:
        {
            CIMeasurementValue* value = [values anyObject];
            
//            num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            
            double newValue = [UOMHelper convertTemperatureValueToUOM:value.value unitIndex:uomIndex];
            num = (NSDecimalNumber *)[NSDecimalNumber numberWithDouble:newValue];
            break;
        }
            
        case CIMeasurementTypeBloodPressure:
        {
            if([(NSString*)plot.identifier isEqualToString:@"Systolic"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeSystolic]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"Diastolic"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeDiastolic]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"Pulse"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePulse]]] anyObject];
                if ([value.value intValue] >= MIN_BPM) {
                    num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
                }
            }
        }
            break;
        case CIMeasurementTypeOxygen:
        {
            if([(NSString*)plot.identifier isEqualToString:@"Oxygen %"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeOxygen]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"Pulse"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePulse]]] anyObject];
                
                if ([value.value intValue] >= MIN_BPM) {
                    num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
                }
            }
        }
            break;
        case CIMeasurementTypePeakFlow:
        {
            if([(NSString*)plot.identifier isEqualToString:@"Spirometer"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypePeakExp]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"FEV1"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeForcedExp]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"FVC"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeForcedVitalCap]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"FEV1/FVC"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeFEV1Ratio]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else {
                break;
            }
            if (num.integerValue == 0) {
                num = nil;
            }
        }
            break;
            
        case CIMeasurementTypePedometer:
        {
            if([(NSString*)plot.identifier isEqualToString:@"Walking Steps"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeWalkingSteps]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            else if([(NSString*)plot.identifier isEqualToString:@"Running Steps"]){
                CIMeasurementValue* value = [[values filteredSetUsingPredicate:[NSPredicate predicateWithFormat:@"typeId == %@", [NSNumber numberWithInteger:CIMeasurementValueTypeRunningSteps]]] anyObject];
                num = [NSDecimalNumber decimalNumberWithDecimal:[value.value decimalValue]];
            }
            
        }
            break;
        default:
            break;
    }
    
    return num;
}

-(NSUInteger)numberOfRecordsForPlot:(CPTPlot *)plot
{
    return [self measurements].count;
}

- (CPTLineStyle*) plotLineStyle
{
    CPTMutableLineStyle *lineStyle = [CPTMutableLineStyle lineStyle];
    
    lineStyle.lineColor = PLOT_GRAY_COLOR;
    
    return lineStyle;
}

- (CPTTextStyle*) plotTextStyle
{
    CPTMutableTextStyle *textStyle = [CPTMutableTextStyle textStyle];
    
    textStyle.color = PLOT_GRAY_COLOR;
    textStyle.fontSize = textStyle.fontSize + 2;
    
    return textStyle;
}

- (NSInteger) xMajorTickLocationGap
{
    NSInteger gap = 1;
    
    NSInteger days = [self dataTotalDays];
    
    if(days == 1) // One day mode
    {
        gap = 6;
    }
    else if(days <= 7) // One week mode
    {
        gap = 1;
    }
    else{
        gap = days/5 + 1;
    }
    
    return gap;
}

- (NSArray*) xMajorTickLocations
{
    NSMutableArray* locations = [[NSMutableArray alloc] init];
    NSInteger start = 1;
    [locations addObject:[NSNumber numberWithInteger: start]];
    
    NSInteger gap = [self xMajorTickLocationGap];
    
    NSInteger duration = 0;
    
    NSInteger days = [self dataTotalDays];
    
    if(days == 1){ // One day mode
        duration = 24/gap;
    }
    else if(days <= 7){ // One week mode
        duration = 7/gap;
    }
    else{
        duration = days/gap;
    }
    
    for (int i = 0; i < duration; i++) {
        [locations addObject:[NSNumber numberWithInteger:start + (i + 1) * gap]];
    }
    
    return locations;
}

-(NSSet*) xAxisLabels
{
    NSArray* locations = [self xMajorTickLocations];
    NSMutableArray* _labels = [[NSMutableArray alloc] init];
    NSCalendar* calendar = [NSCalendar currentCalendar];
    
    NSArray* measurements = [self measurements];
    
    NSDate* fDay = nil;
    
    if(measurements.count){
        CIMeasurement* fMeasurement = [measurements firstObject];
        fDay = fMeasurement.dateCaptured;
    }
    else{
        fDay = [NSDate date];
    }
    NSLocale *currentLocale = [NSLocale currentLocale];  // get the current locale.
    NSString *countryCode = [currentLocale objectForKey:NSLocaleCountryCode];
    NSDateComponents* fComponents = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:fDay];
    fDay = [calendar dateFromComponents:fComponents];
    
    NSInteger days = [self dataTotalDays];
    NSDateFormatter* dayFormatter = [[NSDateFormatter alloc]init];

    if([countryCode isEqualToString:@"ES"])
    {
        [dayFormatter setDateFormat:@"d MMM"];
        timeFormatter = [[NSDateFormatter alloc]init];
        [timeFormatter setDateFormat:@"h:mma"];
    }
    else
    {
        [dayFormatter setDateFormat:@"MMM d"];
        timeFormatter = [[NSDateFormatter alloc]init];
        [timeFormatter setDateFormat:@"h:mma"];
    
    }

    for (int i = 0; i < locations.count; i++) {
        NSInteger offset = [[locations objectAtIndex:i] integerValue] - 1;
        
        CPTAxisLabel* label = nil;
        
        if(days == 1){ // One day mode
            
            NSDate* date = [fDay dateByAddingTimeInterval:60*60*offset];
            
            if(i == 0 || i == 4){
                label =[[CPTAxisLabel alloc]initWithText:[dayFormatter stringFromDate:date] textStyle:[self plotTextStyle]];
            }
            else{
                label =[[CPTAxisLabel alloc]initWithText:[timeFormatter stringFromDate:date] textStyle:[self plotTextStyle]];
            }
        }
        else{
            NSDate* date = [fDay dateByAddingTimeInterval:60*60*24*offset];
            
            label =[[CPTAxisLabel alloc]initWithText:[dayFormatter stringFromDate:date] textStyle:[self plotTextStyle]];
        }
        
        label.tickLocation = CPTDecimalFromInteger(offset + 1);
        
        [_labels addObject:label];
    }
    
    return [NSSet setWithArray:_labels];
}

- (NSArray*) getMinMaxValues
{
    NSArray* minMax = nil;
    
    NSArray* measurements = [self measurements];
    
    NSNumber* min = nil;
    NSNumber* max = nil;
    if(measurements.count > 0){
        
        for (CIMeasurement* measurement in measurements) {
			NSSet* values = measurement.values;
							   
            for (CIMeasurementValue* value in values) {
                double newValue = value.value.doubleValue;
                if (newValue < 0) {
                    continue;
                }
                switch (_measurementType) {
                    case CIMeasurementTypeWeight:
                        newValue = [UOMHelper convertWeightValueToUOM:value.value unitIndex:uomIndex];
                        break;
                    case CIMeasurementTypeBloodSugar:
                        newValue = [UOMHelper convertGlucoseValueToUOM:value.value unitIndex:uomIndex];
                        break;
                    case CIMeasurementTypeTemperature:
                        newValue = [UOMHelper convertTemperatureValueToUOM:value.value unitIndex:uomIndex];
                        break;
                        
                }
                if(!min || min.doubleValue > newValue){
                    min = [NSNumber numberWithDouble: newValue];
                }
                
                if(!max || max.doubleValue < newValue){
                    max = [NSNumber numberWithDouble: newValue];
                }
}
        }
        
        minMax = @[min, max];
    }
    
    return minMax;
}

- (NSDecimal) yMajorIntervalLength
{
    NSDecimal length = CPTDecimalFromInteger(5);
    
    NSArray* minMax = [self getMinMaxValues];
    
    if(!minMax){
        switch (_measurementType) {
            case CIMeasurementTypeWeight:
                length = CPTDecimalFromInteger(50);
                break;
            case CIMeasurementTypeBloodPressure:
                length = CPTDecimalFromInteger(10);
                break;
            case CIMeasurementTypeBloodSugar:
                length = CPTDecimalFromInteger(10);
                break;
            case CIMeasurementTypeOxygen:
                length = CPTDecimalFromInteger(10);
                break;
            case CIMeasurementTypeTemperature:
                length = CPTDecimalFromInteger(10);
                break;
            case CIMeasurementTypePeakFlow:
                length = CPTDecimalFromInteger(50);
                break;
            case CIMeasurementTypePedometer:
                length = CPTDecimalFromInteger(1000);
                break;
            default:
                break;
        }
    }
    
    return length;
}

- (NSString*)yAxisTitle
{
    NSString* title = UOM_DISPLAY_LBS;
    
    switch (_measurementType) {
        case CIMeasurementTypeWeight:
        {
            //title = UOM_DISPLAY_LBS;
            
            if (uomIndex == UOM_DEFAULT_UOM) {
                title = UOM_DISPLAY_LBS;
            } else {
                title = UOM_DISPLAY_KILO;
            }
        }
            break;
        case CIMeasurementTypeBloodPressure:
        {
            title = [NSString stringWithFormat:@"%@/%@", UOM_DISPLAY_MMHG, UOM_DISPLAY_BPM];
        }
            break;
        case CIMeasurementTypeBloodSugar:
        {
            //title = UOM_DISPLAY_MGDL;
            
            if (uomIndex == UOM_DEFAULT_UOM) {
                title = UOM_DISPLAY_MGDL;
            } else {
                title = UOM_DISPLAY_MMOLL;
            }
        }
            break;
        case CIMeasurementTypeOxygen:
        {
            title = [NSString stringWithFormat:@"%@/%@", UOM_DISPLAY_PCT, UOM_DISPLAY_BPM];
        }
            break;
        case CIMeasurementTypeTemperature:
        {
            //title = UOM_DISPLAY_DEGF;
            
            if (uomIndex == UOM_DEFAULT_UOM) {
                title = UOM_DISPLAY_DEGF;
            } else {
                title = UOM_DISPLAY_DEGC;
            }
        }
            break;
        case CIMeasurementTypePeakFlow:
        {
            title = [NSString stringWithFormat:@"%@/%@", UOM_DISPLAY_LMIN, UOM_DISPLAY_FEV];
        }
            break;
        case CIMeasurementTypePedometer:
        {
            title = [NSString stringWithFormat:@"%@", NSLocalizedString(@"steps/day", nil)];
        }
            break;
            
        default:
            break;
    }

    return title;
}

- (IBAction)onDisplayingToggleButtonClicked:(id)sender
{
    self.displayingToggleButton.selected = !self.displayingToggleButton.selected;
    
    [self updateViews];
}

@end
