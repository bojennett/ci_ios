//
//  CILifestyleLibraryViewController.m
//  Gigabyte
//
//  Created by Di Chen on 9/8/14.
//  Copyright (c) 2014 OdysseyInc, LLC. All rights reserved.
//

#import "CILifestyleLibraryViewController.h"
#import "CISettings.h"


@interface CILifestyleLibraryViewController () <WKUIDelegate>

@end

@implementation CILifestyleLibraryViewController
{
    UIWindow *_theWindow;
}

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
    // Do any additional setup after loading the view.
    
  //  self.headerView.title = [CISettings libraryName];
    NSString *libraryName = [CISettings libraryName];
    if ([libraryName isEqualToString:@"biblioteca >"]) {
        self.headerView.title = @"Biblioteca >";
    }
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(videoCallReceived:)
                                                 name:NOTIFICATION_VIDEO_CALL_RECEIVED
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(appIsGoingToBackground:)
                                                 name:NOTIFICATION_APP_GOING_TO_BACKGROUND
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(videoExitFullScreen:)
                                                 name:UIWindowDidBecomeVisibleNotification
                                               object:self.view.window];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(videoEnterFullScreen:)
                                                 name:UIWindowDidBecomeHiddenNotification
                                               object:self.view.window];
    
    WKWebViewConfiguration *theConfiguration = [[WKWebViewConfiguration alloc] init];
    
    _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0,130, self.view.frame.size.width, self.view.frame.size.height - self.headerView.frame.size.height) configuration:theConfiguration];
    
    [self.view addSubview:_webView];
    _webView.UIDelegate = self;
    
    
//    _webView.allowsInlineMediaPlayback = YES;
//    _webView.allowsPictureInPictureMediaPlayback = NO;
//    _webView.delegate = self;
    
    NSString* urlStr = [CISettings configLibraryUrl];
    NSURL* url = [NSURL URLWithString:urlStr];
    
    NSURLRequest* request = [NSURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:30];
    
    [self.webView loadRequest:request];
    
   
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    [self logNavigationEvent:@"Lifestyle_Library"];
}

- (void) dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)videoExitFullScreen:(NSNotification *)notification
{
    UIWindow *theWindow = [notification object];
    _theWindow = theWindow;
    NSLog(@"Window just shown: %@", theWindow);
}

- (void)videoEnterFullScreen:(NSNotification *)notification
{
    UIWindow *theWindow = [notification object];
    _theWindow = nil;
    NSLog(@"Window just hidden: %@", theWindow);
}

- (void)videoCallReceived:(NSNotification *)notification
{
    DLog(@"incoming video call");
    if (_theWindow) {
        _theWindow.hidden = YES;
        [_webView goBack];
    }
    //[self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)appIsGoingToBackground:(NSNotification *)notification
{
    DLog(@"app going to background");
    if (_theWindow) {
        _theWindow.hidden = YES;
        [_webView goBack];
    }
}



#pragma UIWebViewDelegate

// WCJ - this code was a workaround when using UIWebView, which has been replaced with WKWebView.

-(BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType
{
    if (UIAccessibilityIsGuidedAccessEnabled()) {
        
        // Workaround to prevent the "Guided Access Enabled, triple click the home button to exit" message from appearing
        // while navigating within UIWebView in Single App/Guided Access mode.
        // Reference: https://discussions.apple.com/thread/6683907
        if (navigationType == UIWebViewNavigationTypeLinkClicked ) {
            
            navigationType = UIWebViewNavigationTypeOther;
            [webView loadRequest:request];
            
            return NO;
        }
    }
    
    return YES;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
