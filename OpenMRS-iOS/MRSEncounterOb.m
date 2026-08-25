//
//  MRSEncounterOb.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/5/14.
//

#import "MRSEncounterOb.h"
#import "MRSHelperFunctions.h"

@implementation MRSEncounterOb

- (id)initWithCoder:(NSCoder *)aDecoder {
	NSLog(@">>> Entering initWithCoder(aDecoder=%@)", aDecoder);
    self = [super init];
    if (self) {
		NSLog(@"initWithCoder(aDecoder=%@): self → %@", aDecoder, self);
        for (NSString *key in [MRSHelperFunctions allPropertyNames:self]) {
            if (![MRSHelperFunctions isNull:[aDecoder decodeObjectForKey:key]]) {
                [self setValue:[aDecoder decodeObjectForKey:key] forKey:key];
            }
        }
    }
	NSLog(@"<<< Exiting initWithCoder(aDecoder=%@)", aDecoder);
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
	NSLog(@">>> Entering encodeWithCoder(aCoder=%@)", aCoder);
    for (NSString *key in [MRSHelperFunctions allPropertyNames:self]) {
        if (![MRSHelperFunctions isNull:[self valueForKey:key]]) {
            [aCoder encodeObject:[self valueForKey:key] forKey:key];        }
    }
	NSLog(@"<<< Exiting encodeWithCoder(aCoder=%@)", aCoder);
}

@end
