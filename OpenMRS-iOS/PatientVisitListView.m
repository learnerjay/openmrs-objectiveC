//
//  PatientVisitListView.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/2/14.
//

#import "PatientVisitListView.h"
#import "MRSVisit.h"
#import "MRSVisitCell.h"
#import "AppDelegate.h"

@implementation PatientVisitListView

- (id)initWithStyle:(UITableViewStyle)style {
	NSLog(@">>> Entering initWithStyle(style=%@)", style);
    self = [super initWithStyle:style];
    if (self) {
		NSLog(@"initWithStyle(style=%@): self → %@", style, self);
        self.tabBarItem.title = NSLocalizedString(@"Visits", @"Label visits");
        self.tabBarItem.image = [UIImage imageNamed:@"active_visits_tab_bar_icon"];
    }
	NSLog(@"<<< Exiting initWithStyle(style=%@)", style);
    return self;
}

NSLog(@">>> Entering setVisits(visits=%@)", visits);
NSLog(@"<<< Exiting setVisits(visits=%@)", visits);
- (void)setVisits:(NSArray *)visits
{
    _visits = visits;
    [MRSVisitCell updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"setVisits(visits=%@): _visits → %@", visits, _visits);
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
    [MRSVisitCell updateTableViewForDynamicTypeSize:self.tableView];

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Close", @"Label close") style:UIBarButtonItemStylePlain target:self action:@selector(close)];

    self.title = NSLocalizedString(@"Visits", @"Label visits");
}

- (void)close {
	NSLog(@">>> Entering close()");
    UINavigationController *parentNav = self.tabBarController.viewControllers[0];
    PatientViewController *patientVC = parentNav.viewControllers[0];
    [patientVC.refreshingTimer invalidate];
    [self.tabBarController.presentingViewController dismissViewControllerAnimated:YES completion:nil];
	NSLog(@"<<< Exiting close()");
}

- (void)updateFontSize {
	NSLog(@">>> Entering updateFontSize()");
    [MRSVisitCell updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting updateFontSize()");
}

- (void)viewWillAppear:(BOOL)animated {
	NSLog(@">>> Entering viewWillAppear(animated=%@)", animated);
    [super viewWillAppear:animated];
    [MRSVisitCell updateTableViewForDynamicTypeSize:self.tableView];

    UINavigationController *parentNav = self.tabBarController.viewControllers[0];
    PatientViewController *patientVC = parentNav.viewControllers[0];
    patientVC.visitsEdited = YES;
	NSLog(@"viewWillAppear(animated=%@): patientVC.visitsEdited → %@", animated, patientVC.visitsEdited);
    [patientVC updateWithDetailedInfo];
	NSLog(@"<<< Exiting viewWillAppear(animated=%@)", animated);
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
    if (self.visits.count == 0) {
        UILabel *backgroundLabel = [[UILabel alloc] init];
        backgroundLabel.textAlignment = NSTextAlignmentCenter;
        backgroundLabel.text = [NSString stringWithFormat:@"%@", NSLocalizedString(@"No Visits", @"Label -no- -visits-")];
        self.tableView.backgroundView = backgroundLabel;
    } else {
        self.tableView.backgroundView = nil;
    }
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.userInteractionEnabled → %@", tableView, indexPath, cell.userInteractionEnabled);
NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
    return self.visits.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    MRSVisitCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (!cell) {
        cell = [[MRSVisitCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
    }
	NSLog(@"tableView(tableView=%@,indexPath=%@): cell → %@", tableView, indexPath, cell);
    MRSVisit *visit = self.visits[indexPath.row];
    [cell setVisit:visit];
    [cell setIndex:[NSNumber numberWithInteger:indexPath.row+1]];
    [cell setNeedsUpdateConstraints];
    [cell updateConstraintsIfNeeded];
    cell.userInteractionEnabled = NO;
    return cell;
}
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.visits forKey:@"visits"];
    [super encodeRestorableStateWithCoder:coder];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

#pragma mark - UIViewControllerRestoration

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): visitList.restorationIdentifier → %@", identifierComponents, coder, visitList.restorationIdentifier);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): visitList.visits → %@", identifierComponents, coder, visitList.visits);
    PatientVisitListView *visitList = [[PatientVisitListView alloc] initWithStyle:UITableViewStyleGrouped];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    visitList.restorationIdentifier = [identifierComponents lastObject];
    visitList.visits = [coder decodeObjectForKey:@"visits"];
    return visitList;
}
@end
