//
//  OpenMRS_iOSTests.m
//  OpenMRS-iOSTests
//
//  Created by Parker Erway on 12/2/14.
//

#import <UIKit/UIKit.h>
#import <XCTest/XCTest.h>
#import "OpenMRSAPIManager.h"
#import "KeychainItemWrapper.h"
#import "OHHTTPStubs.h"
#import "SyncingEngine.h"


@interface OpenMRS_iOSTests : XCTestCase

@property (nonatomic, strong) KeychainItemWrapper *wrapper;

@end

@implementation OpenMRS_iOSTests

- (void)setUp {
	NSLog(@">>> Entering setUp()");
    [super setUp];
    
    self.wrapper = [[KeychainItemWrapper alloc] initWithIdentifier:@"OpenMRS-iOS" accessGroup:nil];
	NSLog(@"setUp(): self.wrapper → %@", self.wrapper);
    [self.wrapper setObject:@"Admin123" forKey:(__bridge id)(kSecValueData)];
    [self.wrapper setObject:@"admin" forKey:(__bridge id)(kSecAttrAccount)];
    [self.wrapper setObject:@"http://demo.openmrs.org/openmrs" forKey:(__bridge id)(kSecAttrService)];
	NSLog(@"<<< Exiting setUp()");
}

- (void)tearDown {
	NSLog(@">>> Entering tearDown()");
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    [super tearDown];
	NSLog(@"<<< Exiting tearDown()");
}
- (void)testSearchResults {
	NSLog(@">>> Entering testSearchResults()");
    XCTestExpectation *expectation = [self expectationWithDescription:@"login"];
    
    [OpenMRSAPIManager getPatientListWithSearch:@"Mark" online:YES completion:^(NSError *error, NSArray *patients) {
        XCTAssert(!error && patients.count > 0);
        
        [expectation fulfill];
    }];
    
    [self waitForExpectationsWithTimeout:5 handler:^(NSError *error) {
        XCTAssertNil(error);
    }];
	NSLog(@"<<< Exiting testSearchResults()");
}
- (void)testAdminLogin {
	NSLog(@">>> Entering testAdminLogin()");
    [OpenMRSAPIManager logout];
    
    XCTestExpectation *expectation = [self expectationWithDescription:@"login"];
    
    [OpenMRSAPIManager verifyCredentialsWithUsername:@"admin" password:@"Admin123" host:@"http://demo.openmrs.org/openmrs" completion:^(NSError *error) {
        XCTAssert(error == nil);
        
        [expectation fulfill];
    }];
    
    [self waitForExpectationsWithTimeout:5 handler:^(NSError *error) {
        XCTAssertNil(error);
    }];
	NSLog(@"<<< Exiting testAdminLogin()");
}
- (void)testNurseLogin {
	NSLog(@">>> Entering testNurseLogin()");
    [OpenMRSAPIManager logout];
    
    XCTestExpectation *expectation = [self expectationWithDescription:@"login"];
    
    [OpenMRSAPIManager verifyCredentialsWithUsername:@"admin" password:@"Admin123" host:@"http://demo.openmrs.org/openmrs" completion:^(NSError *error) {
        XCTAssert(error == nil);
        
        [expectation fulfill];
    }];
    
    [self waitForExpectationsWithTimeout:5 handler:^(NSError *error) {
        XCTAssertNil(error);
    }];
	NSLog(@"<<< Exiting testNurseLogin()");
}
- (void)testClerkLogin {
	NSLog(@">>> Entering testClerkLogin()");
    [OpenMRSAPIManager logout];
    
    XCTestExpectation *expectation = [self expectationWithDescription:@"login"];
    
    [OpenMRSAPIManager verifyCredentialsWithUsername:@"admin" password:@"Admin123" host:@"http://demo.openmrs.org/openmrs" completion:^(NSError *error) {
        XCTAssert(error == nil);
        
        [expectation fulfill];
    }];
    
    [self waitForExpectationsWithTimeout:5 handler:^(NSError *error) {
        XCTAssertNil(error);
    }];
	NSLog(@"<<< Exiting testClerkLogin()");
}
- (void)testDoctorLogin {
	NSLog(@">>> Entering testDoctorLogin()");
    [OpenMRSAPIManager logout];
    
    XCTestExpectation *expectation = [self expectationWithDescription:@"login"];
    
    [OpenMRSAPIManager verifyCredentialsWithUsername:@"admin" password:@"Admin123" host:@"http://demo.openmrs.org/openmrs" completion:^(NSError *error) {
        XCTAssert(error == nil);
        
        [expectation fulfill];
    }];
    
    [self waitForExpectationsWithTimeout:5 handler:^(NSError *error) {
        XCTAssertNil(error);
    }];
	NSLog(@"<<< Exiting testDoctorLogin()");
}
- (void)testSyncingEngine {
	NSLog(@">>> Entering testSyncingEngine()");
	NSLog(@"<<< Exiting testSyncingEngine()");
    return;

    //given
    MRSPatient *patient = [[MRSPatient alloc] init];
    patient.UUID = @"uuid";
	NSLog(@"testSyncingEngine(): patient.UUID → %@", patient.UUID);
	NSLog(@"testSyncingEngine(): patient.preferredNameUUID → %@", patient.preferredNameUUID);
	NSLog(@"testSyncingEngine(): patient.gender → %@", patient.gender);
	NSLog(@"testSyncingEngine(): patient.givenName → %@", patient.givenName);
	NSLog(@"testSyncingEngine(): patient.familyName → %@", patient.familyName);
	NSLog(@"testSyncingEngine(): patient.upToDate → %@", patient.upToDate);
    patient.preferredNameUUID = @"nameuuid";
    patient.gender = @"M";
    patient.givenName = @"testG";
    patient.familyName = @"testF";
    patient.upToDate = NO;
    [patient saveToCoreData];
    
//    [OHHTTPStubs stubRequestsPassingTest:^BOOL(NSURLRequest *request) {
//        return [request.URL.host isEqualToString:@"demo.openmrs.org"];
//    } withStubResponse:^OHHTTPStubsResponse*(NSURLRequest *request) {
//        // Stub it with our "wsresponse.json" stub file (which is in same bundle as self)
//        NSDictionary* obj = @{ @"stubbed": @"true"};
//        return [OHHTTPStubsResponse responseWithJSONObject:obj statusCode:200 headers:nil];
//    }];
    
    //when
    XCTestExpectation *expectation = [self expectationWithDescription:@"syned"];
    [[SyncingEngine sharedEngine] updateExistingOutOfDatePatients:^(NSError *error) {
        XCTAssertTrue(error==nil);
        
        [expectation fulfill];
    }];
    
    //then
    [self waitForExpectationsWithTimeout:10 handler:^(NSError *error) {
        
        [patient updateFromCoreData];
        BOOL value = patient.upToDate;
        [patient cascadingDelete];
        XCTAssertTrue(value);
    }];
    [OHHTTPStubs removeAllStubs];
}
@end
