//
//  SettingsForm.m
//  OpenMRS-iOS
//
//  Created by Yousef Hamza on 8/15/15.
//

#import "SettingsForm.h"
#import "Constants.h"
#import "KeychainItemWrapper.h"
#import <Instabug/Instabug.h>
#import "AppDelegate.h"
#import "SyncingEngine.h"


@interface SettingsForm () <UIWebViewDelegate>

@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;

@end

@implementation SettingsForm

NSString *kUserName = @"username";
NSString *kHost = @"host";
NSString *kVersion = @"version";
NSString *kSendFeedback = @"sendFeedback";
NSString *kRemoveOfflinePatient = @"removePatient";
NSString *kSyncPatient = @"syncPatient";
NSString *kRefreshInterval = @"refreshInterval";
NSString *kWizardMode = @"wizardMode";
NSString *kShowLocked = @"showLocked";
NSString *kDateFormat = @"dateFormat";
NSString *kTimeFormat = @"timeForamt";
NSString *kDateTimeFormat = @"DateTimeFormat";


- (instancetype)init {
	NSLog(@">>> Entering init()");
    self = [super init];
    if (self) {
		NSLog(@"init(): self → %@", self);
        [[UIStepper appearance] setTintColor:[UIColor colorWithRed:39/255.0 green:139/255.0 blue:146/255.0 alpha:1]];
        [self initForm];
    }
	NSLog(@"<<< Exiting init()");
    return self;
}

- (void)viewDidLoad {
	NSLog(@">>> Entering viewDidLoad()");
    [super viewDidLoad];

    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];
	NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Close", @"Label close") style:UIBarButtonItemStylePlain target:self action:@selector(exitSettings)];
	NSLog(@"<<< Exiting viewDidLoad()");
}

- (void)initForm {
	NSLog(@">>> Entering initForm()");
    KeychainItemWrapper *wrapper = [[KeychainItemWrapper alloc] initWithIdentifier:@"OpenMRS-iOS" accessGroup:nil];
    NSString *username = [wrapper objectForKey:(__bridge id)(kSecAttrAccount)];
    NSString *host = [wrapper objectForKey:(__bridge id)(kSecAttrService)];
    host = [NSString stringWithFormat:@"%@: %@", NSLocalizedString(@"Backend host", @"Label backend host"), host];

	NSLog(@"initForm(): host → %@", host);
    XLFormDescriptor *form = [XLFormDescriptor formDescriptorWithTitle:NSLocalizedString(@"Settings", @"Label settings")];
    XLFormSectionDescriptor *section = [XLFormSectionDescriptor formSection];

    NSString *appVersion = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];

    [form addFormSection:section];

    XLFormRowDescriptor *row = [XLFormRowDescriptor formRowDescriptorWithTag:kUserName rowType:XLFormRowDescriptorTypeInfo title:[NSString stringWithFormat:@"%@: %@", NSLocalizedString(@"Logged in as", @"Label -logged- -in- -as"), username]];
    row.disabled = @YES;
	NSLog(@"initForm(): row.disabled → %@", row.disabled);
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kHost rowType:XLFormRowDescriptorTypeInfo title:host];
    row.disabled = @YES;
	NSLog(@"initForm(): row → %@", row);
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kVersion rowType:XLFormRowDescriptorTypeInfo title:[NSString stringWithFormat:@"%@: %@", NSLocalizedString(@"App version", @"Label version"), appVersion]];
    row.disabled = @YES;
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kSendFeedback rowType:XLFormRowDescriptorTypeButton title:NSLocalizedString(@"About the project", @"Label about the project")];
    row.action.formSelector = @selector(showCredits);
    [row.cellConfig setObject:[UIColor colorWithRed:39/255.0 green:139/255.0 blue:146/255.0 alpha:1] forKey:@"textLabel.color"];
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kSendFeedback rowType:XLFormRowDescriptorTypeButton title:NSLocalizedString(@"Send feedback", @"Label send feedback")];
    row.action.formSelector = @selector(sendFeedback);
    [row.cellConfig setObject:[UIColor colorWithRed:39/255.0 green:139/255.0 blue:146/255.0 alpha:1] forKey:@"textLabel.color"];
    [section addFormRow:row];

    section = [XLFormSectionDescriptor formSection];
    [form addFormSection:section];
	NSLog(@"initForm(): section → %@", section);

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kRemoveOfflinePatient rowType:XLFormRowDescriptorTypeButton title:NSLocalizedString(@"Remove Offline Patients", @"Label -remove- -offline- -patients-")];
    row.action.formSelector = @selector(removeOfflinePatients);
    [row.cellConfig setObject:[UIColor redColor] forKey:@"textLabel.color"];
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kSyncPatient rowType:XLFormRowDescriptorTypeButton title:NSLocalizedString(@"Sync offline patients", @"Label -sync- -offline- -patients-")];
    row.action.formSelector = @selector(syncOfflinePatients);
    [row.cellConfig setObject:[UIColor colorWithRed:39/255.0 green:139/255.0 blue:146/255.0 alpha:1] forKey:@"textLabel.color"];
    [section addFormRow:row];

    double interval = [[NSUserDefaults standardUserDefaults] doubleForKey:UDrefreshInterval];

    //Modifying string
    NSString *intervalLabel = [NSString stringWithFormat:@"%@\n", NSLocalizedString(@"Patient refresh interval", @"Label -patient- -refresh- -interval-")];
    NSArray *tokens = [intervalLabel componentsSeparatedByString:@" "];
    int i=0;
    intervalLabel = @"";
    while (i<tokens.count) {
		NSLog(@"initForm(): intervalLabel → %@", intervalLabel);
        intervalLabel = [intervalLabel stringByAppendingString:[tokens[i] stringByAppendingString:@" "]];
        i++;
        if (i == tokens.count/2) {
            intervalLabel = [intervalLabel stringByAppendingString:@"\n"];
        }
    }
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kRefreshInterval
                                                rowType:XLFormRowDescriptorTypeStepCounter
                                                  title:intervalLabel];
    row.value = @(interval);
    [row.cellConfig setObject:@(0) forKey:@"textLabel.numberOfLines"];
    [row.cellConfig setObject:@(NSLineBreakByWordWrapping) forKey:@"textLabel.lineBreakMode"];
    [section addFormRow:row];

    section = [XLFormSectionDescriptor formSectionWithTitle:@"XForms"];
    [form addFormSection:section];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kWizardMode rowType:XLFormRowDescriptorTypeSelectorActionSheet title:NSLocalizedString(@"XForm View", @"Label xform view")];
    row.selectorOptions = @[NSLocalizedString(@"Single form", @"Label single form"),
                            NSLocalizedString(@"Wizard mode", @"Label wizard mode")];
    BOOL isWizard = [[NSUserDefaults standardUserDefaults] boolForKey:UDisWizard];
    if (isWizard)
        row.value = NSLocalizedString(@"Wizard mode", @"Label wizard mode");
    else
        row.value = NSLocalizedString(@"Single form", @"Label single form");
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kShowLocked
                                                rowType:XLFormRowDescriptorTypeBooleanSwitch
                                                  title:NSLocalizedString(@"Show locked fields", @"Label show locked fileds")];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:UDshowLocked]) {
        row.value = @YES;
    } else {
        row.value = @NO;
    }
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kDateFormat rowType:XLFormRowDescriptorTypeText title:@"dateSubmitFormat"];
    row.value = [[NSUserDefaults standardUserDefaults] objectForKey:UDdateFormat];
    [row.cellConfig setObject:@(0) forKey:@"textLabel.numberOfLines"];
    [row.cellConfig setObject:@(NSLineBreakByWordWrapping) forKey:@"textLabel.lineBreakMode"];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kTimeFormat rowType:XLFormRowDescriptorTypeText title:@"timeSubmitFormat"];
    row.value = [[NSUserDefaults standardUserDefaults] objectForKey:UDtimeFromat];
    [row.cellConfig setObject:@(0) forKey:@"textLabel.numberOfLines"];
    [row.cellConfig setObject:@(NSLineBreakByWordWrapping) forKey:@"textLabel.lineBreakMode"];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    [section addFormRow:row];

    row = [XLFormRowDescriptor formRowDescriptorWithTag:kDateTimeFormat rowType:XLFormRowDescriptorTypeText title:@"dateTimeSubmitFormat"];
    [row.cellConfig setObject:@(0) forKey:@"textLabel.numberOfLines"];
    [row.cellConfig setObject:@(NSLineBreakByWordWrapping) forKey:@"textLabel.lineBreakMode"];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    row.value = [[NSUserDefaults standardUserDefaults] objectForKey:UDdateTimeFormat];
    [section addFormRow:row];

	NSLog(@"<<< Exiting initForm()");
	NSLog(@"initForm(): self.form → %@", self.form);
    self.form = form;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
	NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    if (indexPath.section == 0 && (indexPath.row == 1  || indexPath.row == 2)) {
        return 33;
    } else if(indexPath.section == 1 && indexPath.row == 2) {
        return 66;
    } else {
	NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
        return 44;
    }
}

- (void)exitSettings {
	NSLog(@">>> Entering exitSettings()");
    /* Setting user defaults */

    //Set wizard
    XLFormRowDescriptor *row = [self.form formRowWithTag:kWizardMode];
    if ([row.value isEqualToString: NSLocalizedString(@"Single form", @"Label single form")]) {
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:UDisWizard];
    } else {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:UDisWizard];
    }
    //Set show locked
    row = [self.form formRowWithTag:kShowLocked];
    [[NSUserDefaults standardUserDefaults] setBool:[row.value boolValue] forKey:UDshowLocked];
	NSLog(@"exitSettings(): row → %@", row);

    //Set refresh interval
    row = [self.form formRowWithTag:kRefreshInterval];
    [[NSUserDefaults standardUserDefaults] setDouble:[row.value floatValue] forKey:UDrefreshInterval];

    //set formats
    row = [self.form formRowWithTag:kDateFormat];
    [[NSUserDefaults standardUserDefaults] setObject:row.value forKey:UDdateFormat];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];

    row = [self.form formRowWithTag:kTimeFormat];
    [[NSUserDefaults standardUserDefaults] setObject:row.value forKey:UDtimeFromat];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];

    row = [self.form formRowWithTag:kDateTimeFormat];
    [[NSUserDefaults standardUserDefaults] setObject:row.value forKey:UDdateTimeFormat];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];

    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
	NSLog(@"<<< Exiting exitSettings()");
}

- (void)showCredits {
	NSLog(@">>> Entering showCredits()");
    UIWebView *webview = [[UIWebView alloc] init];
    NSURL *url = [NSURL URLWithString:@"https://wiki.openmrs.org/display/docs/OpenMRS+iOS+Client"];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    webview.delegate = self;
	NSLog(@"showCredits(): webview.delegate → %@", webview.delegate);
    [webview loadRequest:request];

    UIViewController *webVC = [[UIViewController alloc] init];
    webVC.view = webview;
	NSLog(@"showCredits(): webVC.view → %@", webVC.view);
    webVC.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissWebView)];
    webVC.title = NSLocalizedString(@"About the project", @"Label about the project");

    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)];
    UIBarButtonItem *barButton = [[UIBarButtonItem alloc] initWithCustomView:self.activityIndicator];
    [webVC navigationItem].rightBarButtonItem = barButton;
    [self.activityIndicator startAnimating];

    UINavigationController *webViewNav = [[UINavigationController alloc] initWithRootViewController:webVC];

    [self presentViewController:webViewNav animated:YES completion:nil];
	NSLog(@"<<< Exiting showCredits()");
}

- (void)webViewDidStartLoad:(UIWebView *)webView {
	NSLog(@">>> Entering webViewDidStartLoad(webView=%@)", webView);
    [self.activityIndicator startAnimating];
	NSLog(@"<<< Exiting webViewDidStartLoad(webView=%@)", webView);
}

- (void)webViewDidFinishLoad:(UIWebView *)webView {
	NSLog(@">>> Entering webViewDidFinishLoad(webView=%@)", webView);
    [self.activityIndicator stopAnimating];
	NSLog(@"<<< Exiting webViewDidFinishLoad(webView=%@)", webView);
}

- (void)dismissWebView {
	NSLog(@">>> Entering dismissWebView()");
    [self dismissViewControllerAnimated:YES completion:nil];
	NSLog(@"<<< Exiting dismissWebView()");
}

- (void)sendFeedback {
	NSLog(@">>> Entering sendFeedback()");
    [Instabug invokeWithInvocationMode:IBGInvocationModeFeedbackSender];
    [self.tableView deselectRowAtIndexPath:[NSIndexPath indexPathForItem:4 inSection:0] animated:YES];
	NSLog(@"<<< Exiting sendFeedback()");
}

- (void)removeOfflinePatients {
	NSLog(@">>> Entering removeOfflinePatients()");
    AppDelegate *delegate = [[UIApplication sharedApplication] delegate];
    [delegate clearStore];
    [self.tableView deselectRowAtIndexPath:[NSIndexPath indexPathForItem:0 inSection:1] animated:YES];
	NSLog(@"<<< Exiting removeOfflinePatients()");
}

- (void)syncOfflinePatients {
	NSLog(@">>> Entering syncOfflinePatients()");
    [[SyncingEngine sharedEngine] updateExistingOutOfDatePatients:nil];
    [self.tableView deselectRowAtIndexPath:[NSIndexPath indexPathForItem:1 inSection:1] animated:YES];
	NSLog(@"<<< Exiting syncOfflinePatients()");
}

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    return [[self alloc] init];
}
@end
