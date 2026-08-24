//
//  EditPatientForm.m
//  OpenMRS-iOS
//
//  Created by Yousef Hamza on 7/5/15.
//

#import "EditPatientForm.h"
#import "MRSHelperFunctions.h"
#import "MRSDateUtilities.h"
#import "Constants.h"
#import "OpenMRSAPIManager.h"
#import "MBProgressExtension.h"
#import "MRSAlertHandler.h"
#import "Constants.h"

@implementation EditPatientForm

- (instancetype)initWithPatient:(MRSPatient *)patient {
	NSLog(@">>> Entering initWithPatient(patient=%@)", patient);
    self = [super init];
    if (self) {
		NSLog(@"initWithPatient(patient=%@): self → %@", patient, self);
		NSLog(@"initWithPatient(patient=%@): self.patient → %@", patient, self.patient);
        self.patient = patient;
        [self initilaizeForms];
    }
	NSLog(@"<<< Exiting initWithPatient(patient=%@)", patient);
    return self;
}

- (void)viewDidLoad {
	NSLog(@">>> Entering viewDidLoad()");
    [super viewDidLoad];
    self.restorationIdentifier = NSStringFromClass([self class]);
    self.restorationClass = [self class];
	NSLog(@"viewDidLoad(): self.restorationClass → %@", self.restorationClass);

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Close", @"Label close")
                                                                              style:UIBarButtonItemStylePlain
                                                                             target:self
                                                                             action:@selector(close)];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:NSLocalizedString(@"Save", @"Save button label")
                                                                              style:UIBarButtonItemStylePlain
                                                                             target:self
                                                                             action:@selector(processForm)];
																			NSLog(@"<<< Exiting viewDidLoad()");
}

- (void)initilaizeForms {
	NSLog(@">>> Entering initilaizeForms()");
    XLFormDescriptor *form = [XLFormDescriptor formDescriptorWithTitle:NSLocalizedString(@"Edit patient", @"Title -Edit- -patient-")];
    XLFormSectionDescriptor *section;
    XLFormRowDescriptor *row;

    /* =========================================== Person Section =====================================*/
    section = [XLFormSectionDescriptor formSectionWithTitle:NSLocalizedString(@"Person", @"Label named person")];
    [form addFormSection:section];
	NSLog(@"initilaizeForms(): section → %@", section);

    //Gender
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kGender
                                                rowType:XLFormRowDescriptorTypeSelectorSegmentedControl title:@"Gender"];
												NSLog(@"initilaizeForms(): row → %@", row);
    row.selectorOptions = @[
                            NSLocalizedString(@"Male", @"Label female"),
                            NSLocalizedString(@"Female", @"Label male")
                            ];
							NSLog(@"initilaizeForms(): row.selectorOptions → %@", row.selectorOptions);
							NSLog(@"initilaizeForms(): row.value → %@", row.value);
    row.value = row.selectorOptions[0];
    if (self.patient.gender) {
        row.value = [self.patient.gender isEqualToString:@"M"]?row.selectorOptions[0]:row.selectorOptions[1];
    }
    row.required = YES;
	NSLog(@"initilaizeForms(): row.required → %@", row.required);
    [section addFormRow:row];

    //Birthdate estimated
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kbirthdateEstimated
                                                rowType:XLFormRowDescriptorTypeBooleanSwitch
                                                  title:NSLocalizedString(@"BirthDate Estimated", @"Is birth date estimated?")];
    row.value = @0;
    if (self.patient.birthdateEstimated) {
        row.value = [self.patient.birthdateEstimated isEqualToString:@"true"]?@1:@0;
    }
    [section addFormRow:row];

    //Birthdate
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kBirthdate
                                                rowType:XLFormRowDescriptorTypeDate
                                                  title:NSLocalizedString(@"BirthDate", @"Birth date of person")];
    row.required = YES;
    if (self.patient.birthdate) {
        row.value = [MRSDateUtilities dateFromOpenMRSFormattedString:self.patient.birthdate];
    }
    [section addFormRow:row];

    //Dead
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kDead
                                                rowType:XLFormRowDescriptorTypeBooleanCheck
                                                  title:NSLocalizedString(@"Dead", @"Is dead?")];
    row.value = @0;
    if (self.patient.dead) {
        row.value = @1;
    }
    [section addFormRow:row];

    //Cause of Death
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kCauseOfDeath
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"Cause Of Death", @"Cause of death")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    [row.cellConfigAtConfigure setObject:[NSString stringWithFormat:@"%@", NSLocalizedString(@"Required", @"Place holder -required-")] forKey:@"textField.placeholder"];
    if (self.patient.causeOfDeath) {
        row.value = self.patient.causeOfDeath;
    }
    row.required = YES;
    [section addFormRow:row];
    row.hidden = [NSString stringWithFormat:@"$%@!=1", kDead];

    //DeathDate
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kDeathDate
                                                rowType:XLFormRowDescriptorTypeDate
                                                  title:NSLocalizedString(@"Death Date", @"Label death date")];
    if (self.patient.deathDate) {
        row.value = [MRSDateUtilities dateFromOpenMRSFormattedString:self.patient.deathDate];
    }
    row.required = YES;
    [section addFormRow:row];
    row.hidden = [NSString stringWithFormat:@"$%@!=1", kDead];

    /* =========================================== Name Section =====================================*/
    section = [XLFormSectionDescriptor formSectionWithTitle:NSLocalizedString(@"Preferred Name", @"Label named -Preferred- -Name-)")];
    [form addFormSection:section];

    //Given Name
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kGivenName
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"Given Name", @"Given -first name")];
    [row.cellConfigAtConfigure setObject:[NSString stringWithFormat:@"%@", NSLocalizedString(@"Required", @"Place holder -required-")] forKey:@"textField.placeholder"];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.givenName) {
        row.value = self.patient.givenName;
    }
    row.required = YES;
    [section addFormRow:row];

    //Middle Name
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kMiddleName
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"Middle Name", @"Middle name")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.middleName) {
        row.value = self.patient.middleName;
    }
    [section addFormRow:row];

    //Family name
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kFamilyName
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"Family Name", @"Family name")];
    [row.cellConfigAtConfigure setObject:[NSString stringWithFormat:@"%@", NSLocalizedString(@"Required", @"Place holder -required-")] forKey:@"textField.placeholder"];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    row.required = YES;
    if (self.patient.familyName) {
        row.value = self.patient.familyName;
    }
    [section addFormRow:row];

    //Family name2
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kFamilyName2
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@2", NSLocalizedString(@"Family Name", @"Family name")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.familyName2) {
        row.value = self.patient.familyName2;
    }
    [section addFormRow:row];

    /* =========================================== Address Section =====================================*/
    section = [XLFormSectionDescriptor formSectionWithTitle:NSLocalizedString(@"Preferred Address", @"Label named -Preferred- -Address-")];
    [form addFormSection:section];

    //Address 1
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress1
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 1", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address1) {
        row.value = self.patient.address1;
    }
    [section addFormRow:row];

    //Address 2
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress2
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 2", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address2) {
        row.value = self.patient.address2;
    }
    [section addFormRow:row];

    //Address 3
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress3
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 3", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address3) {
        row.value = self.patient.address3;
    }
    [section addFormRow:row];

    //Address 4
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress4
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 4", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address4) {
        row.value = self.patient.address4;
    }
    [section addFormRow:row];

    //Address 5
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress5
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 5", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address5) {
        row.value = self.patient.address5;
    }
    [section addFormRow:row];

    //Address 6
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kAddress2
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:[NSString stringWithFormat:@"%@ 6", NSLocalizedString(@"Address", "Address")]];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.address6) {
        row.value = self.patient.address6;
    }
    [section addFormRow:row];

    //City Village
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kCityVillage
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"City Village", @"City village")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.cityVillage) {
        row.value = self.patient.cityVillage;
    }
    [section addFormRow:row];

    //State Province
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kStateProvince
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"State Province" , @"State province")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.stateProvince) {
        row.value = self.patient.stateProvince;
    }
    [section addFormRow:row];


    //Country
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kCountry
                                                rowType:XLFormRowDescriptorTypeText
                                                  title:NSLocalizedString(@"Country", @"Country")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.country) {
        row.value = self.patient.country;
    }
    [section addFormRow:row];


    //Postal Code
    row = [XLFormRowDescriptor formRowDescriptorWithTag:kPostalCode
                                                rowType:XLFormRowDescriptorTypeInteger
                                                  title:NSLocalizedString(@"Postal Code", @"Postal code")];
    [row.cellConfigAtConfigure setObject:@(NSTextAlignmentRight) forKey:@"textField.textAlignment"];
    if (self.patient.postalCode) {
        row.value = self.patient.postalCode;
    }
    [section addFormRow:row];

	NSLog(@"<<< Exiting initilaizeForms()");
	NSLog(@"initilaizeForms(): self.form → %@", self.form);
    self.form = form;
}
- (void)processForm {
	NSLog(@">>> Entering processForm()");
    NSDictionary *values = self.form.formValues;
    NSLog(@"Values: %@", values);
    if ([self validateForm]) {
        XLFormSectionDescriptor *address_section = self.form.formSections[2];
        for (XLFormRowDescriptor *address_row in address_section.formRows) {
            if (![MRSHelperFunctions isNull:address_row.value]) {
                [self.patient setValue:address_row.value forKey:address_row.tag];
            }
        }

        XLFormSectionDescriptor *name_section = self.form.formSections[1];
        for (XLFormRowDescriptor *name_row in name_section.formRows) {
            if (![MRSHelperFunctions isNull:name_row.value]) {
                [self.patient setValue:name_row.value forKey:name_row.tag];
            }
        }

        if ([values[kGender] isEqualToString:NSLocalizedString(@"Male", @"Label female")]) {
            self.patient.gender = @"M";
        } else {
            self.patient.gender = @"F";
        }
        if ([values[kbirthdateEstimated] integerValue] == 1) {
            self.patient.birthdateEstimated = @"true";
        } else {
            self.patient.birthdateEstimated = @"false";
        }
        if (![MRSHelperFunctions isNull:values[kBirthdate]]) {
            self.patient.birthdate = [MRSDateUtilities openMRSFormatStringWithDate:values[kBirthdate]];
        }
        if (values[kBirthdate]) {
            self.patient.birthdate = [MRSDateUtilities openMRSFormatStringWithDate:values[kBirthdate]];
        }
        if ([values[kDead] boolValue]) {
            self.patient.dead = YES;
            self.patient.causeOfDeath = values[kCauseOfDeath];
        }
        [self updatePatient];

    } else {
        [[[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Error", @"Warning label error")
                                    message:NSLocalizedString(@"Couldn't save patient. Make sure all required fields are filled out", @"Error message")
                                   delegate:nil
                          cancelButtonTitle:@"OK"
                          otherButtonTitles:nil]
         show];
    }
	NSLog(@"<<< Exiting processForm()");
}

- (BOOL)validateForm {
	NSLog(@">>> Entering validateForm()");
    NSArray * array = [self formValidationErrors];
    BOOL valid = YES;
	NSLog(@"validateForm(): valid → %@", valid);
    for(id obj in array) {
        XLFormValidationStatus * validationStatus = [[obj userInfo] objectForKey:XLValidationStatusErrorKey];
        NSString *tag = validationStatus.rowDescriptor.tag;
        if ([tag isEqualToString:kGivenName] || [tag isEqualToString:kFamilyName] || [tag isEqualToString:kAddress1] ||[tag isEqualToString:kBirthdate] || [tag isEqualToString:kCauseOfDeath] ||
            [tag isEqualToString:kDeathDate]){
            UITableViewCell * cell = [self.tableView cellForRowAtIndexPath:[self.form indexPathOfFormRow:validationStatus.rowDescriptor]];
            cell.backgroundColor = [UIColor orangeColor];
			NSLog(@"validateForm(): cell.backgroundColor → %@", cell.backgroundColor);
            [UIView animateWithDuration:0.5 animations:^{
                cell.backgroundColor = [UIColor whiteColor];
            }];
            valid = NO;
        }
    }
	NSLog(@"<<< Exiting validateForm()");
    return valid;
}

- (void)updatePatient {
	NSLog(@">>> Entering updatePatient()");
    [MBProgressExtension showBlockWithTitle:NSLocalizedString(@"Loading", @"Label loading") inView:self.view];
    [OpenMRSAPIManager EditPatient:self.patient completion:^(NSError *error) {
        [MBProgressExtension hideActivityIndicatorInView:self.view];
        if (!error) {
            self.patient.upToDate = YES;
            if ([self.patient isInCoreData]) {
                [self.patient saveToCoreData];
            }
            [MBProgressExtension showSucessWithTitle:NSLocalizedString(@"Done", @"Label done") inView:self.presentingViewController.view];
            [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
        } else {
            if (error.code == errNoInternet || error.code == errNetWorkLost || error.code == errNetworkDown ||
                error.code == errServerNotFound) {
                UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:NSLocalizedString(@"Error saving", @"Warning label -Error- and -Saving-")
                                                                    message:NSLocalizedString(@"Can't save your edits right now, choose Retry to retry now or Save to save your edits offline to sync later", @"Error message")
                                                                   delegate:self
                                                          cancelButtonTitle:NSLocalizedString(@"Cancel", @"Cancel button label")
                                                          otherButtonTitles:NSLocalizedString(@"Retry", @"Retry button label"), NSLocalizedString(@"Save", @"Save button label"), nil];
                [alertView show];
            } else {
                [[MRSAlertHandler alertViewForError:self error:error] show];
            }
        }
    }];
	NSLog(@"<<< Exiting updatePatient()");
}

#pragma mark - UIAlertViewDelegate

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
	NSLog(@">>> Entering alertView(alertView=%@,buttonIndex=%@)", alertView, buttonIndex);
    if (buttonIndex == 1) {
        [self updatePatient];
    } else if (buttonIndex == 2){
        self.patient.upToDate = NO;
        [self.patient saveToCoreData];
        [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
        [MBProgressExtension showSucessWithTitle:NSLocalizedString(@"Saved", @"Response -saved- label") inView:self.presentingViewController.view];
    }
	NSLog(@"<<< Exiting alertView(alertView=%@,buttonIndex=%@)", alertView, buttonIndex);
}

#pragma mark - UIViewStateRestoration

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder {
	NSLog(@">>> Entering encodeRestorableStateWithCoder(coder=%@)", coder);
    [coder encodeObject:self.patient forKey:@"patient"];
	NSLog(@"<<< Exiting encodeRestorableStateWithCoder(coder=%@)", coder);
}

+ (UIViewController *)viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder {
	NSLog(@">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    MRSPatient *patient = [coder decodeObjectForKey:@"patient"];
    EditPatientForm *editPatient = [[EditPatientForm alloc] initWithPatient:patient];
	NSLog(@"<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=%@,coder=%@)", identifierComponents, coder);
    return editPatient;
}
- (void)close {
	NSLog(@">>> Entering close()");
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
	NSLog(@"<<< Exiting close()");
}
@end
