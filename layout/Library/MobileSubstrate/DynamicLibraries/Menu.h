#import <UIKit/UIKit.h>

extern CGFloat gFOVRadius;
extern CGFloat gAimbotSmooth;

@interface FloatingButton : UIButton
@end

@interface FOVCircleView : UIView
@property (nonatomic, assign) CGFloat fovRadius;
@property (nonatomic, strong) CAShapeLayer *circleLayer;
- (void)updateRadius:(CGFloat)r;
@end

@interface ModMenuView : UIView
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSMutableArray *switches;
- (instancetype)initWithFrame:(CGRect)frame;
- (void)toggleMenu;
@end

@interface MenuManager : NSObject
+ (instancetype)shared;
- (void)show;
@end
