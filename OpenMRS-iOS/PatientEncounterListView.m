//
//  PatientEncounterListView.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/2/14.
//

#import "PatientEncounterListView.h"
#import "MRSEncounter.h"
#import "EncounterViewController.h"
#import "MRSHelperFunctions.h"
#import "AppDelegate.h"
#import "PatientViewController.h"
#import "XLForm.h"
#import "XForms.h"
#import "OpenMRS_iOS-Swift.h"

@implementation PatientEncounterListView

- (id)initWithStyle:(UITableViewStyle)style {
	NSLog(@">>> Entering initWithStyle(style=%@)", style);
    self = [super initWithStyle:style];
    if (self) {
		NSLog(@"initWithStyle(style=%@): self → %@", style, self);
        self.tabBarItem.title = NSLocalizedString(@"Encounters", "Label encounters");
        self.tabBarItem.image = [UIImage imageNamed:@"vitals_icon"];
    }
	NSLog(@"<<< Exiting initWithStyle(style=%@)", style);
    return self;
}

NSLog(@">>> Entering setEncounters(encounters=%@)", encounters);
NSLog(@"<<< Exiting setEncounters(encounters=%@)", encounters);
- (void)setEncounters:(NSArray *)encounters
{
    _encounters = encounters;
	NSLog(@"setEncounters(encounters=%@): _encounters → %@", encounters, _encounters);
    [self.tableView reloadData];
}
NSLog(@">>> Entering viewDidLoad()");
NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
NSLog(@"<<< Exiting viewDidLoad()");
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];

    NSNotificationCenter *defaultCenter = [NSNotificationCenter defaultCenter];
    [defaultCenter addObserver:self selector:@selector(updateFontSize) name:UIContentSizeCategoryDidChangeNotification object:nil];
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Close", @"Label close") style:UIBarButtonItemStylePlain target:self action:@selector(close)];

    self.title = NSLocalizedString(@"Encounters", "Label encounters");
}

- (void)close {
	NSLog(@">>> Entering close()");
    UINavigationController *parentNav = self.tabBarController.viewControllers[0];
    PatientViewController *patientVC = parentNav.viewControllers[0];
    [patientVC.refreshingTimer invalidate];
    [self.tabBarController.presentingViewController dismissViewControllerAnimated:YES completion:nil];
	NSLog(@"<<< Exiting close()");
}

- (void)viewDidAppear:(BOOL)animated {
	NSLog(@">>> Entering viewDidAppear(animated=%@)", animated);
    [super viewWillAppear:animated];

    UINavigationController *parentNav = self.tabBarController.viewControllers[0];
    PatientViewController *patientVC = parentNav.viewControllers[0];
    patientVC.encoutersEdited = YES;
	NSLog(@"viewDidAppear(animated=%@): patientVC.encoutersEdited → %@", animated, patientVC.encoutersEdited);
    [patientVC updateWithDetailedInfo];
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting viewDidAppear(animated=%@)", animated);
}

- (void)updateFontSize {
	NSLog(@">>> Entering updateFontSize()");
    [MRSHelperFunctions updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting updateFontSize()");
}

NSLog(@">>> Entering numberOfSectionsInTableView(tableView=%@)", tableView);
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}
NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
NSLog(@"tableView(tableView=%@,section=%@): backgroundLabel.textAlignment → %@", tableView, section, backgroundLabel.textAlignment);
NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
    if (self.encounters.count == 0) {
        UILabel *backgroundLabel = [[UILabel alloc] init];
        backgroundLabel.textAlignment = NSTextAlignmentCenter;
        backgroundLabel.text = [NSString stringWithFormat:@"%@", NSLocalizedString(@"No Encounters", @"Label -no- -encounters-")];
        self.tableView.backgroundView = backgroundLabel;
    } else {
        self.tableView.backgroundView = nil;
    }
	NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
    return self.encounters.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
    }
    MRSEncounter *encounter = self.encounters[indexPath.row];
    cell.textLabel.text = encounter.displayName;
    cell.textLabel.numberOfLines = 0;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}
NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
NSLog(@"tableView(tableView=%@,indexPath=%@): vc.encounter → %@", tableView, indexPath, vc.encounter);
NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    MRSEncounter *encounter = self.encounters[indexPath.row];
    EncounterViewController *vc = [[UIStoryboard storyboardWithName:@"EncounterViewController Storyboard" bundle:[NSBundle mainBundle]] instantiateViewControllerWithIdentifier:@"encounters"];
    vc.encounter = encounter;
    [MBProgressExtension showBlockWithTitle:NSLocalizedString(@"Loading", @"Label loading") inView:self.view];
    [OpenMRSAPIManager getXformWithEncounterUuid:encounter.UUID andName:encounter.displayName completion:^(XForms *form, NSError *error) {
        [MBProgressExtension hideActivityIndicatorInView:self.view];
        if (!error) {
            XLFormViewController *reviewForm = [[XLFormViewController alloc] initWithForm:[form getReviewFormWithTitle:encounter.displayName]];
            reviewForm.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(dismissNew:)];
            [self.navigationController pushViewController:reviewForm animated:YES];
        } else {
            [MRSAlertHandler alertViewForError:self error:error];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }];
}

- (void)dismissNew:(id)sender {
	NSLog(@">>> Entering dismissNew(sender=%@)", sender);
    [self.navigationController popViewControllerAnimated:YES];
	NSLog(@"<<< Exiting dismissNew(sender=%@)", sender);
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.encounters forKey:@"encounters"];
    [super encodeRestorableStateWithCoder:coder];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

#pragma mark - UIViewRestoartion

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): encounterVC.restorationIdentifier → %@", identifierComponents, coder, encounterVC.restorationIdentifier);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): encounterVC.encounters → %@", identifierComponents, coder, encounterVC.encounters);
    PatientEncounterListView *encounterVC = [[PatientEncounterListView alloc] initWithStyle:UITableViewStyleGrouped];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    encounterVC.restorationIdentifier = [identifierComponents lastObject];
    encounterVC.encounters = [coder decodeObjectForKey:@"encounters"];
    return encounterVC;
}
@end
