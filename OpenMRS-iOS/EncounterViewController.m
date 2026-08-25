//
//  EncounterViewController.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/4/14.
//

#import "EncounterViewController.h"
#import "OpenMRSAPIManager.h"
#import "MRSEncounterOb.h"
#import "MBProgressExtension.h"
#import "MRSAlertHandler.h"
#import "OpenMRS_iOS-Swift.h"

@implementation EncounterViewController

- (void)viewDidLoad {
	NSLog(@">>> Entering viewDidLoad()");
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);

	NSLog(@"<<< Exiting viewDidLoad()");
	NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
    self.restorationClass = [self class];
}
NSLog(@">>> Entering setEncounter(encounter=%@)", encounter);
NSLog(@"setEncounter(encounter=%@): self.title → %@", encounter, self.title);
NSLog(@"<<< Exiting setEncounter(encounter=%@)", encounter);
- (void)setEncounter:(MRSEncounter *)encounter
{
    _encounter = encounter;
    self.title = self.encounter.displayName;
	NSLog(@"setEncounter(encounter=%@): _encounter → %@", encounter, _encounter);
    if (encounter.obs == nil) {
        [self refreshData];
    }

    self.tableView.estimatedRowHeight = 44;
}
NSLog(@">>> Entering refreshData()");
NSLog(@"refreshData(): self.encounter → %@", self.encounter);
NSLog(@"<<< Exiting refreshData()");
- (void)refreshData
{
    [MBProgressExtension showBlockWithTitle:NSLocalizedString(@"Loading", @"Label loading") inView:self.view];
    [OpenMRSAPIManager getDetailedDataOnEncounter:self.encounter completion:^(NSError *error, MRSEncounter *detailedEncounter) {
        [MBProgressExtension hideActivityIndicatorInView:self.view];
        if (error != nil) {
            [[MRSAlertHandler alertViewForError:self error:error] show];
        }
        else {
            [MBProgressExtension showSucessWithTitle:NSLocalizedString(@"Completed", @"Label completed") inView:self.view];
            self.encounter = detailedEncounter;
            NSLog(@"obs: %@", self.encounter.obs);
            dispatch_async(dispatch_get_main_queue(), ^ {
                [self.tableView reloadData];
            });
        }
    }];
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
    if (self.encounter.obs.count == 0) {
        UILabel *backgroundLabel = [[UILabel alloc] init];
        backgroundLabel.textAlignment = NSTextAlignmentCenter;
        backgroundLabel.text = [NSString stringWithFormat:@"%@", NSLocalizedString(@"No details", @"Label -no- -details-")];
        self.tableView.backgroundView = backgroundLabel;
    } else {
        self.tableView.backgroundView = nil;
    }
	NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.selectionStyle → %@", tableView, indexPath, cell.selectionStyle);
    return self.encounter.obs.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    EncounterObCell *cell = [tableView dequeueReusableCellWithIdentifier:@"EncounterObCell"];

    MRSEncounterOb *ob = self.encounter.obs[indexPath.row];
    cell.observationLabel.text = ob.display;
    cell.observationLabel.numberOfLines = 0;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.encounter forKey:@"encounter"];
    [super encodeRestorableStateWithCoder:coder];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): encounterVC.encounter → %@", identifierComponents, coder, encounterVC.encounter);
    EncounterViewController *encounterVC = [[EncounterViewController alloc] initWithStyle:UITableViewStyleGrouped];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    encounterVC.encounter = [coder decodeObjectForKey:@"encounter"];
    return encounterVC;
}
@end
