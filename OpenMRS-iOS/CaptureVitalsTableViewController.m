//
//  CaptureVitalsTableViewController.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/12/14.
//

#import "CaptureVitalsTableViewController.h"
#import "OpenMRSAPIManager.h"
#import "LocationListTableViewController.h"
#import "MRSVital.h"
#import "MRSHelperFunctions.h"
#import "MBProgressExtension.h"
#import "MRSAlertHandler.h"

@interface CaptureVitalsTableViewController ()

@end

@implementation CaptureVitalsTableViewController

NSLog(@">>> Entering viewDidLoad()");
NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
NSLog(@"viewDidLoad(): self.fields → %@", self.fields);
NSLog(@"viewDidLoad(): self.textFieldValues → %@", self.textFieldValues);
NSLog(@"<<< Exiting viewDidLoad()");
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];

    NSNotificationCenter *defaultCenter = [NSNotificationCenter defaultCenter];
    [defaultCenter addObserver:self selector:@selector(updateFontSize) name:UIContentSizeCategoryDidChangeNotification object:nil];
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];

    self.title = NSLocalizedString(@"Capture Vitals", @"Label -capture- -vitals-");
    self.fields = @[@ { @"label":@"Height", @"units":@"cm", @"uuid":@"5090AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"},
                    @ { @"label" : @"Weight", @"units" : @"kg", @"uuid" : @"5089AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"},
//                    @{ @"label" : @"Calculated BMI", @"units" : @""},
                    @ { @"label" : @"Temperature", @"units" : @"C", @"uuid" : @"5088AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"},
                    @ { @"label" : @"Pulse", @"units" : @"", @"uuid" : @"5087AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"},
                    @ { @"label" : @"Respiratory rate", @"units" : @"/min", @"uuid" : @"5242AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"},
//                    @{ @"label" : @"Blood Pressure", @"units" : @""},
                    @ { @"label" : @"Blood Oxygen Sat.", @"units" : @"%", @"uuid" : @"5092AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"}];
    if ([MRSHelperFunctions isNull:self.textFieldValues]) {
        self.textFieldValues = [[NSMutableDictionary alloc] init];
    }
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(done)];
    if ([MRSHelperFunctions isNull:self.currentLocation]) {
        self.navigationItem.rightBarButtonItem.enabled = NO;
    }
}

- (void)viewDidAppear:(BOOL)animated {
	NSLog(@">>> Entering viewDidAppear(animated=%@)", animated);
    [super viewWillAppear:animated];

    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting viewDidAppear(animated=%@)", animated);
}

- (void)updateFontSize {
	NSLog(@">>> Entering updateFontSize()");
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting updateFontSize()");
}

NSLog(@">>> Entering cancel()");
NSLog(@"<<< Exiting cancel()");
- (void)cancel
{
    [self dismissViewControllerAnimated:YES completion:nil];
}
NSLog(@">>> Entering done()");
NSLog(@"done(): vital.conceptUUID → %@", vital.conceptUUID);
NSLog(@"done(): vital.value → %@", vital.value);
NSLog(@"<<< Exiting done()");
- (void)done
{
    NSMutableArray *vitals = [[NSMutableArray alloc] init];
    for (NSString *key in self.textFieldValues.allKeys) {
        MRSVital *vital = [[MRSVital alloc] init];
        vital.conceptUUID = key;
        vital.value = self.textFieldValues[key];
        [vitals addObject:vital];
    }

    [MBProgressExtension showBlockWithTitle:NSLocalizedString(@"Loading", @"Label loading") inView:self.view];
    [OpenMRSAPIManager captureVitals:vitals toPatient:self.patient atLocation:self.currentLocation completion:^(NSError *error) {
        [MBProgressExtension hideActivityIndicatorInView:self.view];
        if (!error) {
            [MBProgressExtension showSucessWithTitle:NSLocalizedString(@"Completed", @"Label completed") inView:self.presentingViewController.view];
            if (self.delegate != nil)
            {
                [self.delegate didCaptureVitalsForPatient:self.patient];
            }
            else
            {
                [self dismissViewControllerAnimated:true completion:nil];
            }
        } else {
            [[MRSAlertHandler alertViewForError:self error:error] show];
        }
    }];
}

NSLog(@">>> Entering didReceiveMemoryWarning()");
NSLog(@"<<< Exiting didReceiveMemoryWarning()");
- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

NSLog(@">>> Entering numberOfSectionsInTableView(tableView=%@)", tableView);
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    return 3;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section <= 1) {
        return 1;
    }
    return self.fields.count;
}

NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.selectionStyle → %@", tableView, indexPath, cell.selectionStyle);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.accessoryType → %@", tableView, indexPath, cell.accessoryType);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.backgroundColor → %@", tableView, indexPath, textField.backgroundColor);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.textColor → %@", tableView, indexPath, textField.textColor);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.textAlignment → %@", tableView, indexPath, textField.textAlignment);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.autoresizingMask → %@", tableView, indexPath, textField.autoresizingMask);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.returnKeyType → %@", tableView, indexPath, textField.returnKeyType);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.font → %@", tableView, indexPath, textField.font);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.keyboardType → %@", tableView, indexPath, textField.keyboardType);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.text → %@", tableView, indexPath, textField.text);
NSLog(@"tableView(tableView=%@,indexPath=%@): textField.tag → %@", tableView, indexPath, textField.tag);
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"patientCell"];

        cell.textLabel.text = self.patient.name;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;

        return cell;
    }

    if (indexPath.section == 1) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"locCell"];
        cell.textLabel.text = NSLocalizedString(@"Location", @"Label location");
        if (self.currentLocation) {
            cell.detailTextLabel.text = self.currentLocation.display;
        } else {
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%@...", NSLocalizedString(@"Select", @"Label select")];
        }
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
    NSDictionary *field = self.fields[indexPath.row];
    if ([field[@"units"] length] > 0) {
        cell.textLabel.text = [NSString stringWithFormat:@"%@ (%@)", field[@"label"], field[@"units"]];
    } else {
        cell.textLabel.text = field[@"label"];
    }
    UITextField *textField = [[UITextField alloc] initWithFrame:CGRectMake(cell.bounds.size.width-150, 0, 130, cell.bounds.size.height)];
    textField.backgroundColor = [UIColor clearColor];
    textField.textColor = self.view.tintColor;
    textField.textAlignment = NSTextAlignmentRight;
    textField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    textField.returnKeyType = UIReturnKeyDone;
    textField.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    if (indexPath.row != 3) { //The pulse field.
        textField.keyboardType = UIKeyboardTypeDecimalPad;
    } else {
        textField.keyboardType = UIKeyboardTypeNumbersAndPunctuation;
    }
    [textField addTarget:self action:@selector(textFieldDidUpdate:) forControlEvents:UIControlEventEditingChanged];
    textField.placeholder = NSLocalizedString(@"Value", @"Label value");
    textField.text = self.textFieldValues[field[@"uuid"]];
    textField.tag = indexPath.row;
    [cell addSubview:textField];
	NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 1) {
        LocationListTableViewController *locList = [[LocationListTableViewController alloc] initWithStyle:UITableViewStyleGrouped];
        locList.delegate = self;
        [self.navigationController pushViewController:locList animated:YES];
    } else if (indexPath.section == 2) {
        //Pick the textfield in tableviewcell and make it first responder.
        [(UITextField *)([self.tableView cellForRowAtIndexPath:indexPath].subviews[1]) becomeFirstResponder];
    }
}
NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
	NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
    switch (section) {
    case 0:
        return @"Patient";
        break;
    case 1:
        return NSLocalizedString(@"Location", @"Label location");
        break;
    case 2:
        return NSLocalizedString(@"Vitals", @"Label vitals");
        break;
    default:
        return nil;
        break;
    }
	NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
}
NSLog(@">>> Entering textFieldDidUpdate(sender=%@)", sender);
NSLog(@"<<< Exiting textFieldDidUpdate(sender=%@)", sender);
- (void)textFieldDidUpdate:(UITextField *)sender
{
    NSDictionary *field = self.fields[sender.tag];
    [self.textFieldValues setObject:sender.text forKey:field[@"uuid"]];
}
NSLog(@">>> Entering didChooseLocation(location=%@)", location);
NSLog(@"didChooseLocation(location=%@): self.currentLocation → %@", location, self.currentLocation);
NSLog(@"<<< Exiting didChooseLocation(location=%@)", location);
- (void)didChooseLocation:(MRSLocation *)location
{
    self.currentLocation = location;
    self.navigationItem.rightBarButtonItem.enabled = YES;
    [self.navigationController popToViewController:self animated:YES];
    [self.tableView reloadData];
}

#pragma mark - UIViewControllerRestoration

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    NSLog(@"Values at save: %@", self.textFieldValues);
    [coder encodeObject:self.patient forKey:@"patient"];
    [coder encodeObject:self.fields forKey:@"fields"];
    [coder encodeObject:self.textFieldValues forKey:@"values"];
    [coder encodeObject:self.currentLocation forKey:@"location"];
    [coder encodeObject:self.delegate forKey:@"delegate"];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    CaptureVitalsTableViewController *captureVC = [[CaptureVitalsTableViewController alloc] initWithStyle:UITableViewStyleGrouped];
    captureVC.delegate = [coder decodeObjectForKey:@"delegate"];
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): captureVC.delegate → %@", identifierComponents, coder, captureVC.delegate);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): captureVC.patient → %@", identifierComponents, coder, captureVC.patient);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): captureVC.fields → %@", identifierComponents, coder, captureVC.fields);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): captureVC.textFieldValues → %@", identifierComponents, coder, captureVC.textFieldValues);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): captureVC.currentLocation → %@", identifierComponents, coder, captureVC.currentLocation);
    captureVC.patient = [coder decodeObjectForKey:@"patient"];
    captureVC.fields = [coder decodeObjectForKey:@"fields"];
    captureVC.textFieldValues = [coder decodeObjectForKey:@"values"];
    captureVC.currentLocation = [coder decodeObjectForKey:@"location"];
    NSLog(@"Values at restore: %@", captureVC.textFieldValues);
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    return captureVC;
}

@end
