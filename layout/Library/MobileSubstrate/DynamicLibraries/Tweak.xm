#import <UIKit/UIKit.h>
#import "Menu.h"
#import "Patcher.h"

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            [[MenuManager shared] show];
            [Patcher start];
        });
    });
}

%end
