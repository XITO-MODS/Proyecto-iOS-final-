#import <simd/simd.h>
#import "Patcher.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>

// ============================================================
// OFFSETS — AJUSTA A TU VERSIÓN DE FREE FIRE
// ============================================================
#define OFF_LOCAL_PLAYER    0x0
#define OFF_PLAYER_LIST     0x0
#define OFF_MATRIX          0x0
#define OFF_CAMERA          0x0

__attribute__((unused)) static const uint8_t sigMatrix[] = { 0x00, 0x00, 0x80, 0x3F };


// ============================================================

CGFloat gFOVRadius = 150.0f;
CGFloat gAimbotSmooth = 3.0f;

static BOOL gFeatures[64];
static uintptr_t gBase = 0;
static CADisplayLink *gLink = nil;
static CAShapeLayer *gEspLayer = nil;
static NSMutableArray<UILabel *> *gEspLabels = nil;

@implementation Patcher

+ (void)start {
    gBase = [Patcher getModuleBase];
    NSLog(@"[FFMenu] base = 0x%lx", (unsigned long)gBase);

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [Patcher setupEspLayer];
        gLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
        [gLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    });
}

+ (void)setFeature:(NSInteger)tag enabled:(BOOL)enabled {
    if (tag < 0 || tag >= 64) return;
    gFeatures[tag] = enabled;
    NSLog(@"[FFMenu] %ld -> %@", (long)tag, enabled ? @"ON" : @"OFF");
}

+ (BOOL)isFeatureEnabled:(NSInteger)tag {
    if (tag < 0 || tag >= 64) return NO;
    return gFeatures[tag];
}

#pragma mark - Utilidades

+ (uintptr_t)getModuleBase {
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "FreeFire")) {
            uintptr_t header = (uintptr_t)_dyld_get_image_header(i);
            return header + _dyld_get_image_vmaddr_slide(i);
        }
    }
    return 0;
}

+ (uintptr_t)scan:(const uint8_t *)pattern size:(size_t)size {
    if (!gBase) return 0;
    uintptr_t start = gBase;
    uintptr_t end = gBase + 0x10000000;
    for (uintptr_t p = start; p < end - size; p++) {
        if (memcmp((void *)p, pattern, size) == 0) return p;
    }
    return 0;
}

#pragma mark - Loop

+ (void)tick {
    if (gFeatures[0] || gFeatures[2]) [Patcher drawESP];
    if (gFeatures[7]) [Patcher runAimbot];
}

#pragma mark - ESP

+ (void)setupEspLayer {
    UIWindow *win = [Patcher keyWindow];
    if (!win) return;
    gEspLayer = [CAShapeLayer layer];
    gEspLayer.frame = win.bounds;
    gEspLayer.strokeColor = [UIColor redColor].CGColor;
    gEspLayer.fillColor = [UIColor clearColor].CGColor;
    gEspLayer.lineWidth = 1.5;
    [win.layer addSublayer:gEspLayer];

    gEspLabels = [NSMutableArray array];
    for (int i = 0; i < 30; i++) {
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
        l.font = [UIFont boldSystemFontOfSize:10];
        l.textColor = [UIColor yellowColor];
        l.hidden = YES;
        [win addSubview:l];
        [gEspLabels addObject:l];
    }
}

+ (void)drawESP {
    UIBezierPath *path = [UIBezierPath bezierPath];
    dispatch_async(dispatch_get_main_queue(), ^{
        gEspLayer.path = path.CGPath;
    });
}

+ (CGPoint)w2s:(simd_float4)pos matrix:(float *)m screen:(CGSize)s {
    float w = m[3]*pos.x + m[7]*pos.y + m[11]*pos.z + m[15];
    if (w < 0.001f) return CGPointMake(-1, -1);
    float x = (m[0]*pos.x + m[4]*pos.y + m[8]*pos.z + m[12]) / w;
    float y = (m[1]*pos.x + m[5]*pos.y + m[9]*pos.z + m[13]) / w;
    return CGPointMake((s.width/2)*(1+x), (s.height/2)*(1-y));
}

#pragma mark - Aimbot

+ (void)runAimbot {
    UIWindow *win = [Patcher keyWindow];
    if (!win) return;
    CGPoint center = CGPointMake(win.bounds.size.width/2, win.bounds.size.height/2);
    float bestDist = gFOVRadius;
    (void)center;
    (void)bestDist;
}

#pragma mark - Window

+ (UIWindow *)keyWindow {
    if (@available(iOS 13.0, *)) {
        for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
            if ([sc isKindOfClass:[UIWindowScene class]]) {
                for (UIWindow *w in ((UIWindowScene *)sc).windows) {
                    if (w.isKeyWindow) return w;
                }
            }
        }
    }
    return UIApplication.sharedApplication.keyWindow;
}

@end
