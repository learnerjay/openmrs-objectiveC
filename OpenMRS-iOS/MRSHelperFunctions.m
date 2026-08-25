//
//  MRSHelperFunctions.m
//  OpenMRS-iOS
//
//  Created by Yousef Hamza on 6/16/15.
//

#import "MRSHelperFunctions.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "MRSPatient.h"

@implementation MRSHelperFunctions

NSLog(@">>> Entering allPropertyNames(forClass=%@)", forClass);
NSLog(@"<<< Exiting allPropertyNames(forClass=%@)", forClass);
+ (NSArray *)allPropertyNames:(id)forClass
{
    unsigned count;
    objc_property_t *properties = class_copyPropertyList([forClass class], &count);
    NSMutableArray *propetiesList = [NSMutableArray array];
    for (int i = 0; i < count; i++) {
        objc_property_t property = properties[i];
        NSString *name = [NSString stringWithUTF8String:property_getName(property)];
        [propetiesList addObject:name];
    }
    free(properties);
    return propetiesList;
}

+ (BOOL)isNull:(id)object {
	NSLog(@">>> Entering isNull(object=%@)", object);
    if (object == nil || object == (id)[NSNull null]) {
        return YES;
    } else {
	NSLog(@"<<< Exiting isNull(object=%@)", object);
        return NO;
    }
}

+ (NSString *) formLabelToJSONLabel:(NSString *) label {
	NSLog(@">>> Entering formLabelToJSONLabel(label=%@)", label);
    NSMutableArray *words = (NSMutableArray *)[label componentsSeparatedByString:@" "];
    if (words.count == 1){
        return [label lowercaseString];
    }
    words[0] = [words[0] lowercaseString];;
	NSLog(@"<<< Exiting formLabelToJSONLabel(label=%@)", label);
    return [words componentsJoinedByString:@""];
}

+ (void)updateTableViewForDynamicTypeSize:(UITableView *) tableview {
	NSLog(@">>> Entering updateTableViewForDynamicTypeSize(tableview=%@)", tableview);
    static NSDictionary *cellHeightDictionary;

    if (!cellHeightDictionary) {
        cellHeightDictionary = @{ UIContentSizeCategoryExtraSmall : @33,
                                  UIContentSizeCategorySmall : @33,
                                  UIContentSizeCategoryMedium : @44,
                                  UIContentSizeCategoryLarge : @44,
                                  UIContentSizeCategoryExtraLarge : @55,
                                  UIContentSizeCategoryExtraExtraLarge : @66,
                                  UIContentSizeCategoryExtraExtraExtraLarge : @70
                                  };
								NSLog(@"updateTableViewForDynamicTypeSize(tableview=%@): cellHeightDictionary → %@", tableview, cellHeightDictionary);
    }

    NSString *userSize = [[UIApplication sharedApplication] preferredContentSizeCategory];

    NSNumber *cellHeight = cellHeightDictionary[userSize];
    [tableview setRowHeight:cellHeight.floatValue];
    [tableview reloadData];
	NSLog(@"<<< Exiting updateTableViewForDynamicTypeSize(tableview=%@)", tableview);
}

+ (MRSPatient *)fillPatientWithResponse:(NSDictionary *)results {
	NSLog(@">>> Entering fillPatientWithResponse(results=%@)", results);
    MRSPatient *detailedPatient = [[MRSPatient alloc] init];
    detailedPatient.displayName = results[@"display"];
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.displayName → %@", results, detailedPatient.displayName);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.locationDisplay → %@", results, detailedPatient.locationDisplay);
    detailedPatient.locationDisplay = results[@"location"][@"display"];
    if (![MRSHelperFunctions isNull:results[@"person"][@"preferredAddress"]]) {
        detailedPatient.preferredAddressUUID = results[@"person"][@"preferredAddress"][@"uuid"];
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.preferredAddressUUID → %@", results, detailedPatient.preferredAddressUUID);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address1 → %@", results, detailedPatient.address1);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address2 → %@", results, detailedPatient.address2);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address3 → %@", results, detailedPatient.address3);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address4 → %@", results, detailedPatient.address4);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address5 → %@", results, detailedPatient.address5);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.address6 → %@", results, detailedPatient.address6);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.cityVillage → %@", results, detailedPatient.cityVillage);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.country → %@", results, detailedPatient.country);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.latitude → %@", results, detailedPatient.latitude);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.longitude → %@", results, detailedPatient.longitude);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.postalCode → %@", results, detailedPatient.postalCode);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.stateProvince → %@", results, detailedPatient.stateProvince);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.countyDistrict → %@", results, detailedPatient.countyDistrict);
        detailedPatient.address1 = results[@"person"][@"preferredAddress"][@"address1"];
        detailedPatient.address2 = results[@"person"][@"preferredAddress"][@"address2"];
        detailedPatient.address3 = results[@"person"][@"preferredAddress"][@"address3"];
        detailedPatient.address4 = results[@"person"][@"preferredAddress"][@"address4"];
        detailedPatient.address5 = results[@"person"][@"preferredAddress"][@"address5"];
        detailedPatient.address6 = results[@"person"][@"preferredAddress"][@"address6"];
        detailedPatient.cityVillage = results[@"person"][@"preferredAddress"][@"cityVillage"];
        detailedPatient.country = results[@"person"][@"preferredAddress"][@"country"];
        detailedPatient.latitude = results[@"person"][@"preferredAddress"][@"latitude"];
        detailedPatient.longitude = results[@"person"][@"preferredAddress"][@"longitude"];
        detailedPatient.postalCode = results[@"person"][@"preferredAddress"][@"postalCode"];
        detailedPatient.stateProvince = results[@"person"][@"preferredAddress"][@"stateProvince"];
        detailedPatient.countyDistrict = results[@"person"][@"preferredAddress"][@"countyDistrict"];
        detailedPatient.preferredAddressUUID = results[@"person"][@"preferredAddress"][@"uuid"];
    }
    detailedPatient.birthdate = results[@"person"][@"birthdate"];
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.birthdate → %@", results, detailedPatient.birthdate);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.birthdateEstimated → %@", results, detailedPatient.birthdateEstimated);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.causeOfDeath → %@", results, detailedPatient.causeOfDeath);
    detailedPatient.birthdateEstimated = [results[@"person"][@"birthdateEstimated"] boolValue]?@"true":@"false";
    detailedPatient.causeOfDeath = results[@"person"][@"causeOfDeath"];
    detailedPatient.dead = ((int)results[@"person"][@"dead"] == 1);
    detailedPatient.gender = results[@"person"][@"gender"];
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.gender → %@", results, detailedPatient.gender);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.UUID → %@", results, detailedPatient.UUID);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.name → %@", results, detailedPatient.name);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.preferredNameUUID → %@", results, detailedPatient.preferredNameUUID);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.familyName → %@", results, detailedPatient.familyName);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.familyName2 → %@", results, detailedPatient.familyName2);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.givenName → %@", results, detailedPatient.givenName);
	NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.middleName → %@", results, detailedPatient.middleName);
    detailedPatient.UUID = results[@"uuid"];
    detailedPatient.name = results[@"display"];
    detailedPatient.preferredNameUUID = results[@"person"][@"preferredName"][@"uuid"];
    detailedPatient.familyName = results[@"person"][@"preferredName"][@"familyName"];
    detailedPatient.familyName2 = results[@"person"][@"preferredName"][@"familyName2"];
    detailedPatient.givenName = results[@"person"][@"preferredName"][@"givenName"];
    detailedPatient.middleName = results[@"person"][@"preferredName"][@"middleName"];
    detailedPatient.preferredNameUUID = results[@"person"][@"preferredName"][@"uuid"];
    if (results[@"person"][@"age"] != [NSNull null]) {
        detailedPatient.age = [results[@"person"][@"age"] stringValue];
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.age → %@", results, detailedPatient.age);
		NSLog(@"fillPatientWithResponse(results=%@): detailedPatient.hasDetailedInfo → %@", results, detailedPatient.hasDetailedInfo);
    }
	NSLog(@"<<< Exiting fillPatientWithResponse(results=%@)", results);
    detailedPatient.hasDetailedInfo = YES;
    return detailedPatient;
}

@end
