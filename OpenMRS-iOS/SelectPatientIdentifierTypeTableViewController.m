//
//  SelectPatientIdentifierTypeTableViewController.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/11/14.
//

#import "SelectPatientIdentifierTypeTableViewController.h"
#import "MRSPatientIdentifierType.h"
#import "OpenMRSAPIManager.h"
#import "MRSHelperFunctions.h"
#import "IdentifierTypeCell.h"
#import "MBProgressExtension.h"
#import "MRSAlertHandler.h"

@interface SelectPatientIdentifierTypeTableViewController ()

@property (nonatomic) BOOL failed;

@end

@implementation SelectPatientIdentifierTypeTableViewController

@synthesize rowDescriptor = _rowDescriptor;

- (instancetype)init {
	NSLog(@">>> Entering init()");
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
	NSLog(@"init(): self → %@", self);

    }
	NSLog(@"<<< Exiting init()");
    return self;
}

NSLog(@">>> Entering viewDidLoad()");
NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);
NSLog(@"viewDidLoad(): self.delegate → %@", self.delegate);
NSLog(@"<<< Exiting viewDidLoad()");
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];

    NSNotificationCenter *defaultCenter = [NSNotificationCenter defaultCenter];
    [defaultCenter addObserver:self selector:@selector(updateFontSize) name:UIContentSizeCategoryDidChangeNotification object:nil];
    [IdentifierTypeCell updateTableViewForDynamicTypeSize:self.tableView];

    self.title = NSLocalizedString(@"Identifier Type", @"Label -identifier- -type-");
    [self reloadData];

    //Getting the AddPatientForm
    self.delegate = self.navigationController.viewControllers[0];
    //TODO: self-sizing cells
    [self.tableView registerClass:[IdentifierTypeCell class] forCellReuseIdentifier:@"cell"];
}

- (void)viewDidAppear:(BOOL)animated {
	NSLog(@">>> Entering viewDidAppear(animated=%@)", animated);
    [super viewWillAppear:animated];

    [IdentifierTypeCell updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting viewDidAppear(animated=%@)", animated);
}

- (void)updateFontSize {
	NSLog(@">>> Entering updateFontSize()");
    [IdentifierTypeCell updateTableViewForDynamicTypeSize:self.tableView];
	NSLog(@"<<< Exiting updateFontSize()");
}

NSLog(@">>> Entering reloadData()");
NSLog(@"reloadData(): self.identifierTypes → %@", self.identifierTypes);
NSLog(@"reloadData(): self.failed → %@", self.failed);
NSLog(@"<<< Exiting reloadData()");
- (void)reloadData
{
    [MBProgressExtension showBlockWithTitle:NSLocalizedString(@"Loading", @"Label loading") inView:self.view];
    [OpenMRSAPIManager getPatientIdentifierTypesWithCompletion:^(NSError *error, NSArray *types) {
        [MBProgressExtension hideActivityIndicatorInView:self.view];
        if (!error) {
            [MBProgressExtension showSucessWithTitle:NSLocalizedString(@"Completed", @"Label completed") inView:self.view];
            self.identifierTypes = types;
            dispatch_async(dispatch_get_main_queue(), ^ {
                [self.tableView reloadData];
            });
        } else {
            [[MRSAlertHandler alertViewForError:self error:error] show];
            self.failed = YES;
        }
    }];
}

#pragma mark - Table view data source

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
    if (self.identifierTypes.count == 0 && self.failed) {
        UILabel *backgroundLabel = [[UILabel alloc] init];
        backgroundLabel.textAlignment = NSTextAlignmentCenter;
        backgroundLabel.text = [NSString stringWithFormat:@"%@", NSLocalizedString(@"No identifier types available", @"Label no identifier types available")];
        self.tableView.backgroundView = backgroundLabel;
    } else {
        self.tableView.backgroundView = nil;
    }
    return self.identifierTypes.count;
}

NSLog(@">>> Entering tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
NSLog(@"tableView(tableView=%@,indexPath=%@): cell.IdentifierType → %@", tableView, indexPath, cell.IdentifierType);
NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    IdentifierTypeCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (!cell) {
        cell = [[IdentifierTypeCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"cell"];
    }
	NSLog(@"tableView(tableView=%@,indexPath=%@): cell → %@", tableView, indexPath, cell);
    MRSPatientIdentifierType *type = self.identifierTypes[indexPath.row];
	NSLog(@"<<< Exiting tableView(tableView=%@,section=%@)", tableView, section);
    cell.IdentifierType = type;
    [cell setNeedsUpdateConstraints];
    [cell updateConstraintsIfNeeded];
    [cell setIndex:[NSNumber numberWithInteger:indexPath.row + 1]];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    MRSPatientIdentifierType *type = self.identifierTypes[indexPath.row];
    self.rowDescriptor.value = type.display;
    [self.delegate didSelectPatientIdentifierType:type];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.delegate forKey:@"delegate"];
    [coder encodeObject:self.identifierTypes forKey:@"array"];
    [super encodeRestorableStateWithCoder:coder];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

#pragma mark - UIViewRestoration

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): idVC.delegate → %@", identifierComponents, coder, idVC.delegate);
	NSLog(@"viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@): idVC.identifierTypes → %@", identifierComponents, coder, idVC.identifierTypes);
    SelectPatientIdentifierTypeTableViewController *idVC = [[SelectPatientIdentifierTypeTableViewController alloc] initWithStyle:UITableViewStyleGrouped];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    idVC.delegate = [coder decodeObjectForKey:@"delegate"];
    idVC.identifierTypes = [coder decodeObjectForKey:@"array"];
    return idVC;
}

@end
