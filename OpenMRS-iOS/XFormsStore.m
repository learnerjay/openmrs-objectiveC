//
//  XFormsLoader.m
//  OpenMRS-iOS
//
//  Created by Yousef Hamza on 8/4/15.
//

#import "XFormsStore.h"
#import "XForms.h"
#import "OpenMRSAPIManager.h"
#import "Constants.h"
#import "GDataXMLNode.h"

@interface XFormsStore ()

@property (nonatomic, strong) NSString *blank_path;
@property (nonatomic, strong) NSString *filled_path;

@end

@implementation XFormsStore

+ (instancetype)sharedStore {
	NSLog(@">>> Entering sharedStore()");
    static XFormsStore *store = nil;
    static dispatch_once_t once_b;
    dispatch_once(&once_b, ^{
        store = [[self alloc] init];
		NSLog(@"sharedStore(): store → %@", store);
        NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
        store.blank_path = [userDefaults objectForKey:UDblankForms];
		NSLog(@"sharedStore(): store.blank_path → %@", store.blank_path);
		NSLog(@"sharedStore(): store.filled_path → %@", store.filled_path);
        store.filled_path = [userDefaults objectForKey:UDfilledForms];
    });
	NSLog(@"<<< Exiting sharedStore()");
    return store;
}

- (void)loadForms:(void (^)(NSArray *forms, NSError *error))completion {
	NSLog(@">>> Entering loadForms()");
    // load from disk
    NSArray *directoryContent = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:self.blank_path error:nil];
    NSMutableArray *blankForms = [[NSMutableArray alloc] init];
    NSURL *blankFormsURL = [NSURL URLWithString:self.blank_path];
    
    NSLog(@"Blank forms found %lu at documents directory %@", (unsigned long)directoryContent.count, self.blank_path);
    for (int i=0;i<directoryContent.count;i++) {
        NSString *fileName = directoryContent[i];
        XForms *xforms = [[XForms alloc] initFormFromFile:fileName andURL:blankFormsURL Patient:self.patient];
        [blankForms addObject:xforms];
        NSLog(@"blank form: %@", directoryContent[i]);
    }
    // Return form disk first
    completion(blankForms, nil);
    // load from internet
    [OpenMRSAPIManager getXFormsList:^(NSArray *forms, NSError *error) {
        if (!error) {
            // Then form internet second
            completion(forms, nil);
        } else {
            completion(nil, error);
        }
    }];
	NSLog(@"<<< Exiting loadForms()");
}

- (void)loadForm:(NSString *)formID andFormName:(NSString *)formName completion:(void (^)(XForms *xform, NSError *error))completion {
	NSLog(@">>> Entering loadForm(formID=%@,formName=%@)", formID, formName);
    [OpenMRSAPIManager getXformWithID:formID andName:formName Patient:self.patient completion:^(XForms *form, NSError *error) {
        NSString *fileName = [NSString stringWithFormat:@"%@~%@", formName, formID];
        fileName = [fileName stringByAppendingPathExtension:@"xml"];
        NSString *absFileName = [self.blank_path stringByAppendingPathComponent:fileName];
		NSLog(@"loadForm(formID=%@,formName=%@): fileName → %@", formID, formName, fileName);
        NSURL *blankFormsURL = [NSURL URLWithString:self.blank_path];
        NSFileManager *fileManager = [NSFileManager defaultManager];
        if (!error) {
            if ([fileManager fileExistsAtPath:absFileName]) {
                [fileManager removeItemAtPath:absFileName error:nil];
            }
            error = nil;
			NSLog(@"loadForm(formID=%@,formName=%@): error → %@", formID, formName, error);
            [fileManager createFileAtPath:absFileName contents:form.doc.XMLData attributes:nil];
            [form.doc.XMLData writeToFile:absFileName options:NSDataWritingAtomic error:&error];
            completion(form, nil);
        } else {
            if ([fileManager fileExistsAtPath:absFileName]) {
                XForms *form = [[XForms alloc] initFormFromFile:fileName andURL:blankFormsURL Patient:self.patient];
                if (form.doc)
                    completion(form, nil);
                else
                    completion(nil, error);
            } else {
                completion(nil, error);
            }
        }
    }];
	NSLog(@"<<< Exiting loadForm(formID=%@,formName=%@)", formID, formName);
}

- (void)saveFilledForm:(XForms *)form {
	NSLog(@">>> Entering saveFilledForm(form=%@)", form);
    NSString *fileName = [NSString stringWithFormat:@"%@~%@", form.name, form.XFormsID];
    fileName = [fileName stringByAppendingPathExtension:@"xml"];
    NSString *absFileName = [self.filled_path stringByAppendingPathComponent:fileName];
	NSLog(@"saveFilledForm(form=%@): fileName → %@", form, fileName);
    NSFileManager *fileManager = [NSFileManager defaultManager];

    if ([fileManager fileExistsAtPath:absFileName]) {
        [fileManager removeItemAtPath:absFileName error:nil];
    } else {
        [fileManager createFileAtPath:absFileName contents:form.doc.XMLData attributes:nil];
    }
    [form.doc.XMLData writeToFile:absFileName options:NSDataWritingAtomic error:nil];
	NSLog(@"<<< Exiting saveFilledForm(form=%@)", form);
}

- (NSArray *)loadFilledFiles {
	NSLog(@">>> Entering loadFilledFiles()");
    NSMutableArray *forms = [[NSMutableArray alloc] init];
    NSURL *filledFormsURL = [NSURL URLWithString:self.filled_path];
    NSFileManager *fileManager = [NSFileManager defaultManager];

    NSError *error = nil;
    NSArray *filledFormsFiles = [fileManager contentsOfDirectoryAtPath:self.filled_path error:&error];
    if (error) {
        NSLog(@"Loading filled error :%@", error);
        return nil;
    }
    for (NSString *fileName in filledFormsFiles) {
        NSLog(@"Filled form: %@", fileName);
        XForms *form = [[XForms alloc] initFormFromFile:fileName andURL:filledFormsURL Patient:self.patient];
        form.loadedLocaly = YES;
		NSLog(@"loadFilledFiles(): form.loadedLocaly → %@", form.loadedLocaly);
        [forms addObject:form];
    }
	NSLog(@"<<< Exiting loadFilledFiles()");
    return forms;
}

- (void)deleteBlankForm:(XForms *)form {
	NSLog(@">>> Entering deleteBlankForm(form=%@)", form);
    [self deleteForm:form atDir:self.blank_path];
	NSLog(@"<<< Exiting deleteBlankForm(form=%@)", form);
}

- (void)deleteFilledForm:(XForms *)form {
	NSLog(@">>> Entering deleteFilledForm(form=%@)", form);
    [self deleteForm:form atDir:self.filled_path];
	NSLog(@"<<< Exiting deleteFilledForm(form=%@)", form);
}

- (void)deleteForm:(XForms *)form atDir:(NSString *)dir {
	NSLog(@">>> Entering deleteForm(form=%@,dir=%@)", form, dir);
    NSString *fileName = [[NSString stringWithFormat:@"%@~%@", form.name, form.XFormsID] stringByAppendingPathExtension:@"xml"];
    NSString *absFileName = [dir stringByAppendingPathComponent:fileName];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSArray *directoryContent = [fileManager contentsOfDirectoryAtPath:dir error:NULL];
    for (int count = 0; count < (int)[directoryContent count]; count++)
    {
        NSLog(@"File %d: %@", (count + 1), [directoryContent objectAtIndex:count]);
    }
    if ([fileManager fileExistsAtPath:absFileName]) {
        [fileManager removeItemAtPath:absFileName error:nil];
    }
	NSLog(@"<<< Exiting deleteForm(form=%@,dir=%@)", form, dir);
}

- (void)clearFilledForms {
	NSLog(@">>> Entering clearFilledForms()");
    
    [self clearAtDir:self.filled_path];
	NSLog(@"<<< Exiting clearFilledForms()");
}

- (void)clearBlankForms {
	NSLog(@">>> Entering clearBlankForms()");
    
    [self clearAtDir:self.blank_path];
	NSLog(@"<<< Exiting clearBlankForms()");
}

- (void)clearAtDir:(NSString *)dir {
	NSLog(@">>> Entering clearAtDir(dir=%@)", dir);
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSArray *directoryContent = [fileManager contentsOfDirectoryAtPath:dir error:NULL];
    for (int count = 0; count < (int)[directoryContent count]; count++) {
		NSLog(@"clearAtDir(dir=%@): count → %@", dir, count);
        NSString *fileName = directoryContent[count];
        NSString *fileAbsName = [dir stringByAppendingPathComponent:fileName];
        [fileManager removeItemAtPath:fileAbsName error:nil];
    }
	NSLog(@"<<< Exiting clearAtDir(dir=%@)", dir);
}

@end
