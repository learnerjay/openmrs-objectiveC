//
//  main.m
//  OpenMRS-iOS
//
//  Created by Parker Erway on 12/2/14.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"

int main(int argc, char * argv[])
{
	NSLog(@">>> Entering main(argc=%@,argv=%@)", argc, argv);
    @autoreleasepool {
		NSLog(@"<<< Exiting main(argc=%@,argv=%@)", argc, argv);
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
