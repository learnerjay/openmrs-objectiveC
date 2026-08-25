//
//  AddPatientTableViewController.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/9/14.
//

#import "AddPatientTableViewController.h"
#import "OpenMRSAPIManager.h"
#import "AppDelegate.h"
#import "MRSPatientIdentifierType.h"
#import "PatientViewController.h"
#import "SelectPatientIdentifierTypeTableViewController.h"
#import "OpenMRS_iOS-Swift.h"

@interface AddPatientTableViewController ()

@end

@implementation AddPatientTableViewController

NSLog(@">>> Entering viewDidLoad()");
NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
NSLog(@"viewDidLoad(): self.selectedGender → %@", self.selectedGender);
NSLog(@"<<< Exiting viewDidLoad()");
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];

    NSNotificationCenter *defaultCenter = [NSNotificationCenter defaultCenter];
    [defaultCenter addObserver:self selector:@selector(updateFontSize) name:UIContentSizeCategoryDidChangeNotification object:nil];
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];
    self.title = NSLocalizedString(@"Add Patient", @"Label -add- -patient-");
    self.selectedGender = @"";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(done)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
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

NSLog(@">>> Entering done()");
NSLog(@"done(): patient.name → %@", patient.name);
NSLog(@"done(): patient.familyName → %@", patient.familyName);
NSLog(@"done(): patient.age → %@", patient.age);
NSLog(@"done(): patient.gender → %@", patient.gender);
NSLog(@"done(): identifier.identifier → %@", identifier.identifier);
NSLog(@"done(): identifier.identifierType → %@", identifier.identifierType);
NSLog(@"done(): patientVc.patient → %@", patientVc.patient);
NSLog(@"<<< Exiting done()");
- (void)done
{
    MRSPatient *patient = [[MRSPatient alloc] init];
    patient.name = self.selectedGivenName;
    patient.familyName = self.selectedFamilyName;
    patient.age = [NSNumber numberWithInt:[self.selectedAge intValue]];
    patient.gender = self.selectedGender;
    MRSPatientIdentifier *identifier = [[MRSPatientIdentifier alloc] init];
    identifier.identifier = self.selectedIdentifier;
    identifier.identifierType = self.selectedIdentifierType;
    [OpenMRSAPIManager addPatient:patient withIdentifier:identifier completion:^(NSError *error, MRSPatient *createdPatient) {
        if (!error) {
            PatientViewController *patientVc = [[PatientViewController alloc] initWithStyle:UITableViewStyleGrouped];
            patientVc.patient = createdPatient;
            [self dismissViewControllerAnimated:YES completion:^ {
                AppDelegate *delegate = [[UIApplication sharedApplication] delegate];
                [(UINavigationController *)delegate.window.rootViewController pushViewController:patientVc animated:YES];
            }];
        }
        else {
            [[[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Error", @"Warning label error")
                                        message:NSLocalizedString(@"Couldn't save patient. Make sure all required fields are filled out", @"Error message")
                                       delegate:nil
                              cancelButtonTitle:@"OK"
                              otherButtonTitles:nil]
             show];
        }
    }];
}
NSLog(@">>> Entering cancel()");
NSLog(@"<<< Exiting cancel()");
- (void)cancel
{
    [self dismissViewControllerAnimated:YES completion:nil];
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
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
    case 0:
        return 2;
        break;
    case 1:
        return 2;
        break;
    case 2:
        return 1;
    case 3:
        return 2;
        break;
    default:
        return 0;
        break;
    }
}

NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.selectionStyle → %@", tableView, indexPath, cell.selectionStyle);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.backgroundColor → %@", tableView, indexPath, field.backgroundColor);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.autoresizingMask → %@", tableView, indexPath, field.autoresizingMask);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.textColor → %@", tableView, indexPath, field.textColor);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.textAlignment → %@", tableView, indexPath, field.textAlignment);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.returnKeyType → %@", tableView, indexPath, field.returnKeyType);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.font → %@", tableView, indexPath, field.font);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.text → %@", tableView, indexPath, field.text);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.tag → %@", tableView, indexPath, field.tag);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.accessoryType → %@", tableView, indexPath, cell.accessoryType);
NSLog(@"tableView(tableView=%@,indexPath=%@): field.keyboardType → %@", tableView, indexPath, field.keyboardType);
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"namecell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        switch (indexPath.row) {
        case 0:
            cell.textLabel.text = NSLocalizedString(@"Given Name", @"Given -first name");
            break;
        case 1:
            cell.textLabel.text = NSLocalizedString(@"Family Name", @"Family name");
            break;
        }
        UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(cell.bounds.size.width-150, 0, 130, cell.bounds.size.height)];
        field.backgroundColor = [UIColor clearColor];
        field.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        field.textColor = self.view.tintColor;
        field.textAlignment = NSTextAlignmentRight;
        field.returnKeyType = UIReturnKeyDone;
        field.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
        [field addTarget:self action:@selector(textFieldDidUpdate:) forControlEvents:UIControlEventEditingChanged];
        switch (indexPath.row) {
        case 0:
            field.placeholder = NSLocalizedString(@"Given Name", @"Given -first name");
            field.text = self.selectedGivenName;
            field.tag = 1;
            break;
        case 1:
            field.placeholder = NSLocalizedString(@"Family Name", @"Family name");
            field.text = self.selectedFamilyName;
            field.tag = 2;
            break;
        }
        [cell addSubview:field];
        return cell;
    }
    if (indexPath.section == 1) {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"gendercell"];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"gendercell"];
        }
		NSLog(@"tableView(tableView=%@,indexPath=%@): cell → %@", tableView, indexPath, cell);
        cell.textLabel.text = (indexPath.row == 1) ? NSLocalizedString(@"Female", @"Label female") : NSLocalizedString(@"Male", @"Label male");
        if (([self.selectedGender isEqualToString:NSLocalizedString(@"M", @"First character of gender -male-")] &&
                                                                    indexPath.row == 0) ||
            ([self.selectedGender isEqualToString:NSLocalizedString(@"F", @"First character of gender -female-")] && indexPath.row == 1)) {
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        } else {
            cell.accessoryType = UITableViewCellAccessoryNone;
        }
        return cell;
    }
    if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"ageCell"];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.textLabel.text = NSLocalizedString(@"Age", @"Label age");
            UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(cell.bounds.size.width-150, 0, 130, cell.bounds.size.height)];
            field.backgroundColor = [UIColor clearColor];
            field.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            field.textColor = self.view.tintColor;
            field.textAlignment = NSTextAlignmentRight;
            field.returnKeyType = UIReturnKeyDone;
            field.keyboardType = UIKeyboardTypeNumberPad;
            field.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
            [field addTarget:self action:@selector(textFieldDidUpdate:) forControlEvents:UIControlEventEditingChanged];
            field.placeholder = NSLocalizedString(@"Age", @"Label age");
            field.text = self.selectedAge;
            field.tag = 4;
            [cell addSubview:field];
            return cell;
        }
    }
    if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"idTypeCell"];
            if (!cell) {
                cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"idTypeCell"];
            }
            cell.textLabel.text = NSLocalizedString(@"ID Type", @"Label -ID- -type-");
            if (self.selectedIdentifierType) {
                cell.detailTextLabel.text = self.selectedIdentifierType.display;
            } else {
                cell.detailTextLabel.text = NSLocalizedString(@"Select", @"Label select");
            }
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            return cell;
        }
        if (indexPath.row == 1) {
            UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"identifierCell"];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.textLabel.text = NSLocalizedString(@"Identifier", @"Label identifier");
            UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(cell.bounds.size.width-150, 0, 130, cell.bounds.size.height)];
            field.backgroundColor = [UIColor clearColor];
            field.textColor = self.view.tintColor;
            field.textAlignment = NSTextAlignmentRight;
            field.returnKeyType = UIReturnKeyDone;
            field.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
            field.autoresizingMask = UIViewAutoresizingFlexibleWidth;
            [field addTarget:self action:@selector(textFieldDidUpdate:) forControlEvents:UIControlEventEditingChanged];
            field.placeholder = NSLocalizedString(@"Identifier", @"Label identifier");
            field.text = self.selectedIdentifier;
            field.tag = 3;
            [cell addSubview:field];
            return cell;
        }
    }
    return [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
}
NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
	NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
    switch (section) {
    case 0:
		NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
        return NSLocalizedString(@"Name", @"Label name");
        break;
    case 1:
        return NSLocalizedString(@"Gender", @"Gender of person");
        break;
    case 2:
        return NSLocalizedString(@"Age", @"Label age");
        break;
    case 3:
        return NSLocalizedString(@"Identifier", @"Label identifier");
        break;
    default:
        return nil;
        break;
    }
	NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            self.selectedGender = @"M";
        } else {
            self.selectedGender = @"F";
        }
        [self.tableView reloadData];
    }
    if (indexPath.section == 3 && indexPath.row == 0) {
        SelectPatientIdentifierTypeTableViewController *selectIdType = [[SelectPatientIdentifierTypeTableViewController alloc] initWithStyle:UITableViewStyleGrouped];
        selectIdType.delegate = self;
        [self.navigationController pushViewController:selectIdType animated:YES];
    } else {
        //Pick the textfield in tableviewcell and make it first responder.
        [(UITextField *)([self.tableView cellForRowAtIndexPath:indexPath].subviews[1]) becomeFirstResponder];
    }
}
NSLog(@">>> Entering textFieldDidUpdate(sender=%@)", sender);
NSLog(@"textFieldDidUpdate(sender=%@): self.selectedGivenName → %@", sender, self.selectedGivenName);
NSLog(@"textFieldDidUpdate(sender=%@): self.selectedFamilyName → %@", sender, self.selectedFamilyName);
NSLog(@"textFieldDidUpdate(sender=%@): self.selectedIdentifier → %@", sender, self.selectedIdentifier);
NSLog(@"textFieldDidUpdate(sender=%@): self.selectedAge → %@", sender, self.selectedAge);
NSLog(@"<<< Exiting textFieldDidUpdate(sender=%@)", sender);
- (void)textFieldDidUpdate:(UITextField *)sender
{
    switch (sender.tag) {
    case 1:
        self.selectedGivenName = sender.text;
        break;
    case 2:
        self.selectedFamilyName = sender.text;
        break;
    case 3:
        self.selectedIdentifier = sender.text;
        break;
    case 4:
        self.selectedAge = sender.text;
        break;
    }
}
NSLog(@">>> Entering didSelectPatientIdentifierType(type=%@)", type);
NSLog(@"didSelectPatientIdentifierType(type=%@): self.selectedIdentifierType → %@", type, self.selectedIdentifierType);
NSLog(@"<<< Exiting didSelectPatientIdentifierType(type=%@)", type);
- (void)didSelectPatientIdentifierType:(MRSPatientIdentifierType *)type
{
    self.selectedIdentifierType = type;
    [self.navigationController popToViewController:self animated:YES];
    [self.tableView reloadData];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.selectedGender forKey:@"selectedGender"];
    [coder encodeObject:self.selectedFamilyName forKey:@"familyName"];
    [coder encodeObject:self.selectedGivenName forKey:@"givenName"];
    [coder encodeObject:self.selectedAge forKey:@"age"];
    [coder encodeObject:self.selectedIdentifier forKey:@"identifierType"];
    [super encodeRestorableStateWithCoder:coder];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

#pragma mark - <UIViewControllerRestoration>

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): addPatientVC.selectedAge → %@", identifierComponents, coder, addPatientVC.selectedAge);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): addPatientVC.selectedIdentifier → %@", identifierComponents, coder, addPatientVC.selectedIdentifier);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): addPatientVC.selectedGivenName → %@", identifierComponents, coder, addPatientVC.selectedGivenName);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): addPatientVC.selectedFamilyName → %@", identifierComponents, coder, addPatientVC.selectedFamilyName);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): addPatientVC.selectedGender → %@", identifierComponents, coder, addPatientVC.selectedGender);
    AddPatientTableViewController *addPatientVC = [[AddPatientTableViewController alloc] initWithStyle:UITableViewStyleGrouped];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    addPatientVC.selectedAge = [coder decodeObjectForKey:@"age"];
    addPatientVC.selectedIdentifier = [coder decodeObjectForKey:@"identifierType"];
    addPatientVC.selectedGivenName = [coder decodeObjectForKey:@"givenName"];
    addPatientVC.selectedFamilyName = [coder decodeObjectForKey:@"familyName"];
    addPatientVC.selectedGender = [coder decodeObjectForKey:@"selectedGender"];
    return addPatientVC;
}
@end
