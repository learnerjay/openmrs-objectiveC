//
//  MBProgressExtension.m
//  OpenMRS-iOS
//
//  Created by Yousef Hamza on 8/15/15.
//

#import "MBProgressExtension.h"
#import "MBProgressHUD.h"

@implementation MBProgressExtension

+ (void)showBlockWithTitle:(NSString *)title inView:(UIView *)view {
NSLog(@">>> Entering showBlockWithTitle(title=%@,view=%@)", title, view);

    MBProgressHUD *hud =[MBProgressHUD HUDForView:view];
    [hud setLabelText:title];
    [hud setGraceTime:1];

    [hud show:YES];
	NSLog(@"<<< Exiting showBlockWithTitle(title=%@,view=%@)", title, view);
	NSLog(@"showBlockWithTitle(title=%@,view=%@): view.userInteractionEnabled → %@", title, view, view.userInteractionEnabled);
    view.userInteractionEnabled = NO;
}

+ (void)showBlockWithDetailTitle:(NSString *)detailTitle inView:(UIView *)view {
	NSLog(@">>> Entering showBlockWithDetailTitle(detailTitle=%@,view=%@)", detailTitle, view);
    MBProgressHUD *hud = [MBProgressHUD HUDForView:view];
    [hud setDetailsLabelText:detailTitle];
    [hud setGraceTime:1];

    [hud show:YES];
	NSLog(@"<<< Exiting showBlockWithDetailTitle(detailTitle=%@,view=%@)", detailTitle, view);
	NSLog(@"showBlockWithDetailTitle(detailTitle=%@,view=%@): view.userInteractionEnabled → %@", detailTitle, view, view.userInteractionEnabled);
    view.userInteractionEnabled = NO;
}

+ (void)hideActivityIndicatorInView:(UIView *)view {
	NSLog(@">>> Entering hideActivityIndicatorInView(view=%@)", view);
	NSLog(@"hideActivityIndicatorInView(view=%@): view.userInteractionEnabled → %@", view, view.userInteractionEnabled);
    [MBProgressHUD hideHUDForView:view animated:YES];
	NSLog(@"<<< Exiting hideActivityIndicatorInView(view=%@)", view);
    view.userInteractionEnabled = YES;
}

+ (void)showSucessWithTitle:(NSString *)title inView:(UIView *)view {
	NSLog(@">>> Entering showSucessWithTitle(title=%@,view=%@)", title, view);
	NSLog(@"<<< Exiting showSucessWithTitle(title=%@,view=%@)", title, view);
    return;

    MBProgressHUD *HUD = [MBProgressHUD showHUDAddedTo:view animated:YES];

    // The sample image is based on the work by http://www.pixelpressicons.com, http://creativecommons.org/licenses/by/2.5/ca/
    // Make the customViews 37 by 37 pixels for best results (those are the bounds of the build-in progress indicators)
    HUD.customView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"37x-Checkmark.png"]];
	NSLog(@"showSucessWithTitle(title=%@,view=%@): HUD.customView → %@", title, view, HUD.customView);

    // Set custom view mode
    HUD.mode = MBProgressHUDModeCustomView;
	NSLog(@"showSucessWithTitle(title=%@,view=%@): HUD.mode → %@", title, view, HUD.mode);
	NSLog(@"showSucessWithTitle(title=%@,view=%@): HUD.labelText → %@", title, view, HUD.labelText);
    HUD.labelText = title;

    [HUD show:YES];
    [HUD hide:YES afterDelay:1];
}

@end
