#import "Menu.h"
#import "Patcher.h"

static ModMenuView *gMenu = nil;
static FloatingButton *gButton = nil;

#pragma mark - Floating Button

@implementation FloatingButton
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor colorWithRed:0.1 green:0.6 blue:0.9 alpha:0.85];
        self.layer.cornerRadius = frame.size.width / 2;
        self.layer.masksToBounds = YES;
        [self setTitle:@"FF" forState:UIControlStateNormal];
        self.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self addGestureRecognizer:pan];
        [self addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}
- (void)handlePan:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
- (void)toggleMenu { [gMenu toggleMenu]; }
@end

#pragma mark - FOV Circle

@implementation FOVCircleView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
        self.circleLayer = [CAShapeLayer layer];
        self.circleLayer.strokeColor = [UIColor cyanColor].CGColor;
        self.circleLayer.fillColor = [UIColor colorWithRed:0 green:1 blue:1 alpha:0.05].CGColor;
        self.circleLayer.lineWidth = 1.5;
        [self.layer addSublayer:self.circleLayer];
        [self updateRadius:gFOVRadius];
    }
    return self;
}

- (void)updateRadius:(CGFloat)r {
    self.fovRadius = r;
    CGFloat d = r * 2;
    CGRect rect = CGRectMake(self.bounds.size.width/2 - r,
                             self.bounds.size.height/2 - r, d, d);
    UIBezierPath *p = [UIBezierPath bezierPathWithOvalInRect:rect];
    self.circleLayer.path = p.CGPath;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self updateRadius:self.fovRadius];
}
@end

#pragma mark - Mod Menu View

@implementation ModMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.92];
        self.layer.cornerRadius = 12;
        self.layer.masksToBounds = YES;
        self.hidden = YES;

        UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, frame.size.width, 40)];
        title.text = @"  FREE FIRE MENU";
        title.font = [UIFont boldSystemFontOfSize:15];
        title.textColor = [UIColor cyanColor];
        title.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1];
        [self addSubview:title];

        UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
        close.frame = CGRectMake(frame.size.width - 45, 5, 35, 30);
        [close setTitle:@"✕" forState:UIControlStateNormal];
        [close setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
        [close addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:close];

        self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 40, frame.size.width, frame.size.height - 40)];
        self.scrollView.alwaysBounceVertical = YES;
        [self addSubview:self.scrollView];

        self.switches = [NSMutableArray array];

        NSArray *options = @[
            @"ESP Player", @"ESP Line", @"ESP Box", @"ESP Name",
            @"ESP Health", @"ESP Distance", @"ESP Skeleton",
            @"Aimbot Enable", @"Aimbot Silent", @"Aimbot FOV", @"Aimbot Smooth",
            @"Aimbot Visible Check", @"Aimbot Ignore Knocked",
            @"No Recoil", @"No Spread", @"Fast Fire", @"No Reload",
            @"Speed Hack", @"Jump Hack", @"Instant Land", @"No Fall Damage",
            @"Wallhack", @"Ghost Mode", @"Auto Headshot", @"Radar Hack",
            @"Always Headshot", @"No Fog", @"No Grass", @"Unlock 120FPS"
        ];

        CGFloat y = 10;
        NSInteger tag = 0;
        for (NSString *opt in options) {
            if (tag == 7) {
                y = [self addSliderAtY:y title:@"FOV Radius" min:50 max:500 value:gFOVRadius tag:100];
                y = [self addSliderAtY:y title:@"Aimbot Smooth" min:0.5 max:10 value:gAimbotSmooth tag:101];
            }

            UIView *row = [[UIView alloc] initWithFrame:CGRectMake(10, y, frame.size.width - 20, 36)];
            row.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1];
            row.layer.cornerRadius = 6;

            UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, row.frame.size.width - 70, 36)];
            lbl.text = opt;
            lbl.textColor = [UIColor whiteColor];
            lbl.font = [UIFont systemFontOfSize:13];
            [row addSubview:lbl];

            UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(row.frame.size.width - 60, 3, 50, 30)];
            sw.tag = tag;
            sw.onTintColor = [UIColor cyanColor];
            [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            [row addSubview:sw];
            [self.switches addObject:sw];

            [self.scrollView addSubview:row];
            y += 42;
            tag++;
        }
        self.scrollView.contentSize = CGSizeMake(frame.size.width, y);
    }
    return self;
}

- (CGFloat)addSliderAtY:(CGFloat)y title:(NSString *)title min:(CGFloat)mn max:(CGFloat)mx value:(CGFloat)val tag:(NSInteger)tg {
    UIView *row = [[UIView alloc] initWithFrame:CGRectMake(10, y, self.bounds.size.width - 20, 55)];
    row.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1];
    row.layer.cornerRadius = 6;

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 4, row.bounds.size.width - 20, 18)];
    lbl.text = [NSString stringWithFormat:@"%@: %.0f", title, val];
    lbl.textColor = [UIColor cyanColor];
    lbl.font = [UIFont systemFontOfSize:12];
    lbl.tag = tg * 10;
    [row addSubview:lbl];

    UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(10, 25, row.bounds.size.width - 20, 25)];
    sl.minimumValue = mn;
    sl.maximumValue = mx;
    sl.value = val;
    sl.tag = tg;
    sl.tintColor = [UIColor cyanColor];
    [sl addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
    [row addSubview:sl];

    [self.scrollView addSubview:row];
    return y + 60;
}

- (void)sliderChanged:(UISlider *)sl {
    UILabel *lbl = [self.scrollView viewWithTag:sl.tag * 10];
    if (sl.tag == 100) {
        gFOVRadius = sl.value;
        lbl.text = [NSString stringWithFormat:@"FOV Radius: %.0f", sl.value];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"FOVChanged" object:nil];
    } else if (sl.tag == 101) {
        gAimbotSmooth = sl.value;
        lbl.text = [NSString stringWithFormat:@"Aimbot Smooth: %.1f", sl.value];
    }
}

- (void)switchChanged:(UISwitch *)sw {
    [Patcher setFeature:sw.tag enabled:sw.isOn];
    if (sw.tag == 9) {
        UIWindow *w = [Patcher keyWindow];
        FOVCircleView *v = (FOVCircleView *)[w viewWithTag:9999];
        v.hidden = !sw.isOn;
        if (sw.isOn) [w bringSubviewToFront:v];
    }
}

- (void)toggleMenu {
    self.hidden = !self.hidden;
    if (!self.hidden) {
        [self.superview bringSubviewToFront:self];
    }
}
@end

#pragma mark - Menu Manager

@implementation MenuManager
+ (instancetype)shared {
    static MenuManager *s = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [MenuManager new]; });
    return s;
}

- (void)show {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [Patcher keyWindow];
        if (!win) return;

        CGRect screen = win.bounds;
        gButton = [[FloatingButton alloc] initWithFrame:CGRectMake(screen.size.width - 70, 120, 50, 50)];
        [win addSubview:gButton];

        gMenu = [[ModMenuView alloc] initWithFrame:CGRectMake(screen.size.width/2 - 170,
                                                             screen.size.height/2 - 280,
                                                             340, 560)];
        [win addSubview:gMenu];

        FOVCircleView *fov = [[FOVCircleView alloc] initWithFrame:win.bounds];
        fov.tag = 9999;
        fov.hidden = YES;
        [win insertSubview:fov atIndex:0];

        [[NSNotificationCenter defaultCenter] addObserverForName:@"FOVChanged" object:nil queue:nil usingBlock:^(NSNotification * _Nonnull note) {
            dispatch_async(dispatch_get_main_queue(), ^{
                FOVCircleView *v = (FOVCircleView *)[win viewWithTag:9999];
                [v updateRadius:gFOVRadius];
            });
        }];
    });
}
@end
