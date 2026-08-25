//
//  SelectEncounterTypeView.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/5/14.
//

#import "SelectEncounterTypeView.h"
#import "OpenMRSAPIManager.h"
#import "MRSEncounterType.h"
@implementation SelectEncounterTypeView
NSLog(@">>> Entering viewDidLoad()");
NSLog(@"<<< Exiting viewDidLoad()");
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.title = NSLocalizedString(@"Select Type", @"Label -select- -type-");
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancel)];
    [self refreshEncounterTypes];
}
NSLog(@">>> Entering cancel()");
NSLog(@"<<< Exiting cancel()");
- (void)cancel
{
    [self dismissViewControllerAnimated:YES completion:nil];
}
NSLog(@">>> Entering setEncounterTypes(encounterTypes=%@)", encounterTypes);
NSLog(@"<<< Exiting setEncounterTypes(encounterTypes=%@)", encounterTypes);
- (void)setEncounterTypes:(NSArray *)encounterTypes
{
    _encounterTypes = encounterTypes;
	NSLog(@"setEncounterTypes(encounterTypes=%@): _encounterTypes → %@", encounterTypes, _encounterTypes);
    [self.tableView reloadData];
}
NSLog(@">>> Entering refreshEncounterTypes()");
NSLog(@"refreshEncounterTypes(): self.encounterTypes → %@", self.encounterTypes);
NSLog(@"<<< Exiting refreshEncounterTypes()");
- (void)refreshEncounterTypes
{
    [OpenMRSAPIManager getEncounterTypesWithCompletion:^(NSError *error, NSArray *types) {
        if (!error) {
            self.encounterTypes = types;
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
NSLog(@"<<< Exiting tableView(tableView=%@,indexPath=%@)", tableView, indexPath);
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSLog(@">>> Entering tableView(tableView=%@,section=%@)", tableView, section);
    return self.encounterTypes.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"cell"];
    }
	NSLog(@"tableView(tableView=%@,indexPath=%@): cell → %@", tableView, indexPath, cell);
    MRSEncounterType *type = self.encounterTypes[indexPath.row];
    cell.textLabel.text = type.display;
    return cell;
}
@end
