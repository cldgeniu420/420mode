#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <stdlib.h>
#import <string.h>
#import <math.h>

#pragma mark - Settings Keys & Session Counters

static NSString *const k420Enabled           = @"m420_v4_enabled";
static NSString *const k420AccentIndex       = @"m420_v4_accent_index";
static NSString *const k420GlassStyle        = @"m420_v4_glass_style";
static NSString *const k420RecolorGreen      = @"m420_v4_recolor_green";
static NSString *const k420OLEDBlack         = @"m420_v4_oled_black";
static NSString *const k420CoverRadiusMode   = @"m420_v4_cover_radius";

static NSString *const k420FloatingTabBar    = @"m420_v4_floating_tabbar";
static NSString *const k420GlassLens         = @"m420_v4_glass_lens";
static NSString *const k420CompactDock       = @"m420_v4_compact_dock";

static NSString *const k420CapsuleMiniPlayer = @"m420_v4_capsule_miniplayer";
static NSString *const k420MiniPlayerGlow    = @"m420_v4_miniplayer_glow";

static NSString *const k420LyricsPreset      = @"m420_v4_lyrics_preset";
static NSString *const k420LyricsGlow        = @"m420_v4_lyrics_glow";
static NSString *const k420LyricsDimInactive = @"m420_v4_lyrics_dim";
static NSString *const k420LyricsCenter      = @"m420_v4_lyrics_center";
static NSString *const k420LyricsScale       = @"m420_v4_lyrics_scale";

static NSString *const k420NoAds             = @"m420_v4_no_ads";
static NSString *const k420UnlimitedSkips    = @"m420_v4_unlimited_skips";
static NSString *const k420OnDemand          = @"m420_v4_on_demand";
static NSString *const k420HideUpsells       = @"m420_v4_hide_upsells";

static NSString *const k420Haptics           = @"m420_v4_haptics";
static NSString *const k420HapticsStrength   = @"m420_v4_haptics_strength";
static NSString *const k420KeepAwake         = @"m420_v4_keep_awake";
static NSString *const k420ShakeMenu         = @"m420_v4_shake_menu";
static NSString *const k420FloatingQuickBtn  = @"m420_v4_floating_btn";

static NSInteger gM420BlockedAdsCount        = 0;
static NSInteger gM420PatchedPacketsCount    = 0;
static NSInteger gM420BlockedUpsellsCount    = 0;

static NSString *const kM420ThemeChangedNotif = @"Mod420ThemeChangedNotification";

#pragma mark - Defaults & Theme Helpers

static BOOL M420Bool(NSString *key, BOOL def) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return ([ud objectForKey:key] == nil) ? def : [ud boolForKey:key];
}

static void M420SetBool(NSString *key, BOOL val) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setBool:val forKey:key];
    [ud synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kM420ThemeChangedNotif object:nil];
}

static NSInteger M420Int(NSString *key, NSInteger def) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return ([ud objectForKey:key] == nil) ? def : [ud integerForKey:key];
}

static void M420SetInt(NSString *key, NSInteger val) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setInteger:val forKey:key];
    [ud synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kM420ThemeChangedNotif object:nil];
}

static CGFloat M420Float(NSString *key, CGFloat def) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    return ([ud objectForKey:key] == nil) ? def : (CGFloat)[ud floatForKey:key];
}

static void M420SetFloat(NSString *key, CGFloat val) {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setFloat:(float)val forKey:key];
    [ud synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kM420ThemeChangedNotif object:nil];
}

static NSArray<NSString *> *M420ThemeNames(void) {
    return @[
        @"Apple Music Red",
        @"420 Emerald",
        @"Liquid Cyan",
        @"Purple Haze",
        @"Ocean Blue",
        @"Sunset Gold"
    ];
}

static UIColor *M420AccentColor(void) {
    switch (M420Int(k420AccentIndex, 0)) {
        case 1:  return [UIColor colorWithRed:0.000 green:0.902 blue:0.463 alpha:1.0]; // #00E676
        case 2:  return [UIColor colorWithRed:0.196 green:0.843 blue:0.933 alpha:1.0]; // #32D7EE
        case 3:  return [UIColor colorWithRed:0.749 green:0.353 blue:0.949 alpha:1.0]; // #BF5AF2
        case 4:  return [UIColor colorWithRed:0.039 green:0.518 blue:1.000 alpha:1.0]; // #0A84FF
        case 5:  return [UIColor colorWithRed:1.000 green:0.839 blue:0.039 alpha:1.0]; // #FFD60A
        default: return [UIColor colorWithRed:0.980 green:0.176 blue:0.282 alpha:1.0]; // #FA2D48
    }
}

static UIBlurEffectStyle M420BlurStyle(void) {
    switch (M420Int(k420GlassStyle, 0)) {
        case 1:  return UIBlurEffectStyleSystemChromeMaterialDark;
        case 2:  return UIBlurEffectStyleSystemThickMaterialDark;
        default: return UIBlurEffectStyleSystemUltraThinMaterialDark;
    }
}

static void M420FireImpactHaptic(void) {
    if (!M420Bool(k420Haptics, YES)) return;
    NSInteger s = M420Int(k420HapticsStrength, 0);
    UIImpactFeedbackStyle style = UIImpactFeedbackStyleLight;
    if (s == 1) style = UIImpactFeedbackStyleMedium;
    else if (s == 2) style = UIImpactFeedbackStyleRigid;
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:style];
    [gen impactOccurred];
}

static void M420FireSelectionHaptic(void) {
    if (!M420Bool(k420Haptics, YES)) return;
    static UISelectionFeedbackGenerator *selGen = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        selGen = [[UISelectionFeedbackGenerator alloc] init];
    });
    [selGen selectionChanged];
}

static void M420ApplyKeepAwake(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication sharedApplication].idleTimerDisabled = M420Bool(k420KeepAwake, NO);
    });
}

static BOOL M420IsSpotifyGreen(UIColor *color) {
    if (!color) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    return (a > 0.5 && g > 0.55 && r < 0.35 && b < 0.55 && (g - r) > 0.30 && (g - b) > 0.15);
}

static BOOL M420IsSpotifyDarkGray(UIColor *color) {
    if (!color) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    return (a > 0.90 && r > 0.02 && r < 0.13 && g > 0.02 && g < 0.13 && b > 0.02 && b < 0.13 &&
            fabs(r - g) < 0.035 && fabs(g - b) < 0.035);
}

static UIImage *M420BadgeIcon(NSString *symbolName, UIColor *bgColor) {
    CGSize size = CGSizeMake(30.0, 30.0);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height)
                                                        cornerRadius:7.5];
        [bgColor setFill];
        [path fill];

        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:15.0
                                                                                          weight:UIImageSymbolWeightSemibold];
        UIImage *sym = [[UIImage systemImageNamed:symbolName withConfiguration:cfg]
                        imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (sym) {
            [[UIColor whiteColor] setFill];
            CGSize s = sym.size;
            CGRect r = CGRectMake((size.width - s.width) / 2.0, (size.height - s.height) / 2.0, s.width, s.height);
            [sym drawInRect:r];
        }
    }];
}

static BOOL M420IsOwnController(UIViewController *vc) {
    if (!vc) return NO;
    NSString *cls = NSStringFromClass([vc class]);
    if ([cls hasPrefix:@"Mod420"]) return YES;
    if ([vc isKindOfClass:[UINavigationController class]]) {
        UIViewController *root = ((UINavigationController *)vc).viewControllers.firstObject;
        if (root && [NSStringFromClass([root class]) hasPrefix:@"Mod420"]) return YES;
    }
    return NO;
}

static NSString *M420FormattedCacheSize(void) {
    NSString *cacheDir = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator *en = [fm enumeratorAtPath:cacheDir];
    unsigned long long total = 0;
    NSString *file = nil;
    while ((file = [en nextObject])) {
        NSDictionary *attrs = [fm attributesOfItemAtPath:[cacheDir stringByAppendingPathComponent:file] error:nil];
        total += [attrs fileSize];
    }
    double mb = (double)total / (1024.0 * 1024.0);
    return [NSString stringWithFormat:@"%.1f МБ", mb];
}

#pragma mark - Sleep Timer Manager

@interface Mod420SleepTimer : NSObject
@property (nonatomic, assign) NSInteger remainingMinutes;
@property (nonatomic, strong) NSTimer *timer;
+ (instancetype)shared;
- (void)startWithMinutes:(NSInteger)minutes;
- (void)cancel;
@end

@implementation Mod420SleepTimer

+ (instancetype)shared {
    static Mod420SleepTimer *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[Mod420SleepTimer alloc] init]; });
    return inst;
}

- (void)startWithMinutes:(NSInteger)minutes {
    [self cancel];
    if (minutes <= 0) return;
    self.remainingMinutes = minutes;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:60.0
                                                  target:self
                                                selector:@selector(tick)
                                                userInfo:nil
                                                 repeats:YES];
}

- (void)tick {
    self.remainingMinutes -= 1;
    if (self.remainingMinutes <= 0) {
        [self cancel];
        exit(0);
    }
}

- (void)cancel {
    [self.timer invalidate];
    self.timer = nil;
    self.remainingMinutes = 0;
}

@end

#pragma mark - Floating Quick Button (Optional)

@interface Mod420Presenter : NSObject
+ (instancetype)shared;
- (void)openSettings;
- (void)syncFloatingButton;
@end

@interface Mod420FloatingButton : UIButton
@end

@implementation Mod420FloatingButton
- (instancetype)init {
    self = [super initWithFrame:CGRectMake(16.0, 120.0, 52.0, 52.0)];
    if (self) {
        self.layer.cornerRadius = 26.0;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = NO;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.45;
        self.layer.shadowRadius = 10.0;
        self.layer.shadowOffset = CGSizeMake(0, 4);

        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
        UIVisualEffectView *bg = [[UIVisualEffectView alloc] initWithEffect:blur];
        bg.frame = self.bounds;
        bg.userInteractionEnabled = NO;
        bg.layer.cornerRadius = 26.0;
        bg.layer.cornerCurve = kCACornerCurveContinuous;
        bg.clipsToBounds = YES;
        bg.layer.borderWidth = 1.0;
        bg.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        [self insertSubview:bg atIndex:0];

        [self setTitle:@"420" forState:UIControlStateNormal];
        self.titleLabel.font = [UIFont systemFontOfSize:14.0 weight:UIFontWeightHeavy];
        [self setTitleColor:M420AccentColor() forState:UIControlStateNormal];

        [self addTarget:self action:@selector(onTap) forControlEvents:UIControlEventTouchUpInside];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
        [self addGestureRecognizer:pan];
    }
    return self;
}

- (void)onTap {
    M420FireImpactHaptic();
    [[Mod420Presenter shared] openSettings];
}

- (void)onPan:(UIPanGestureRecognizer *)gr {
    UIView *sup = self.superview;
    if (!sup) return;
    CGPoint delta = [gr translationInView:sup];
    CGPoint c = CGPointMake(self.center.x + delta.x, self.center.y + delta.y);
    c.x = MAX(32.0, MIN(sup.bounds.size.width - 32.0, c.x));
    c.y = MAX(80.0, MIN(sup.bounds.size.height - 120.0, c.y));
    self.center = c;
    [gr setTranslation:CGPointZero inView:sup];
}
@end

#pragma mark - Sub-Settings: Appearance

@interface Mod420AppearanceVC : UITableViewController
@end

@implementation Mod420AppearanceVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Внешний вид";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)section {
    return (section == 0) ? 3 : 2;
}

- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)section {
    return (section == 0) ? @"Цвета и материал Liquid Glass" : @"Фон и кнопки";
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    UIColor *accent = M420AccentColor();
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    if (ip.section == 0) {
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        if (ip.row == 0) {
            NSArray *names = M420ThemeNames();
            NSInteger idx = M420Int(k420AccentIndex, 0);
            cell.textLabel.text = @"Акцентная тема";
            cell.detailTextLabel.text = names[(idx >= 0 && idx < (NSInteger)names.count) ? idx : 0];
            cell.detailTextLabel.textColor = accent;
        } else if (ip.row == 1) {
            NSArray *glass = @[@"Ultra Liquid", @"Chrome Dark", @"Deep Frosted"];
            NSInteger g = M420Int(k420GlassStyle, 0);
            cell.textLabel.text = @"Стиль стекла";
            cell.detailTextLabel.text = glass[(g >= 0 && g < 3) ? g : 0];
        } else {
            NSArray *radii = @[@"Apple (12 pt)", @"Мягкий (18 pt)", @"Чёткий (4 pt)"];
            NSInteger r = M420Int(k420CoverRadiusMode, 0);
            cell.textLabel.text = @"Скругление обложек";
            cell.detailTextLabel.text = radii[(r >= 0 && r < 3) ? r : 0];
        }
        return cell;
    }

    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = accent;
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Перекраска зелёных кнопок";
        sw.tag = 1;
        sw.on = M420Bool(k420RecolorGreen, YES);
    } else {
        cell.textLabel.text = @"OLED True Black (#000000)";
        sw.tag = 2;
        sw.on = M420Bool(k420OLEDBlack, NO);
    }
    cell.accessoryView = sw;
    return cell;
}

- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420RecolorGreen, sw.isOn);
    else M420SetBool(k420OLEDBlack, sw.isOn);
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section != 0) return;

    NSArray *options = nil;
    NSString *title = nil;
    NSString *key = nil;
    if (ip.row == 0) {
        title = @"Акцентная тема 420";
        options = M420ThemeNames();
        key = k420AccentIndex;
    } else if (ip.row == 1) {
        title = @"Стиль стекла Liquid Glass";
        options = @[@"Ultra Liquid", @"Chrome Dark", @"Deep Frosted"];
        key = k420GlassStyle;
    } else {
        title = @"Скругление обложек";
        options = @[@"Apple (12 pt)", @"Мягкий (18 pt)", @"Чёткий (4 pt)"];
        key = k420CoverRadiusMode;
    }

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSInteger i = 0; i < (NSInteger)options.count; i++) {
        [sheet addAction:[UIAlertAction actionWithTitle:options[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            M420FireSelectionHaptic();
            M420SetInt(key, i);
            self.view.tintColor = M420AccentColor();
            [self.tableView reloadData];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

@end

#pragma mark - Sub-Settings: Tab Bar & Player

@interface Mod420TabBarVC : UITableViewController
@end

@implementation Mod420TabBarVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Нижняя панель";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 3; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return @"Проведите пальцем вдоль нижней панели, чтобы перетащить стеклянную линзу Liquid Glass между вкладками.";
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = M420AccentColor();
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Плавающая капсула (Apple Dock)";
        cell.detailTextLabel.text = @"Панель парит над нижним краем с эффектом стекла";
        sw.tag = 1; sw.on = M420Bool(k420FloatingTabBar, YES);
    } else if (ip.row == 1) {
        cell.textLabel.text = @"Стеклянная линза при свайпе";
        cell.detailTextLabel.text = @"Скользящий пузырь Liquid Glass с виброоткликом";
        sw.tag = 2; sw.on = M420Bool(k420GlassLens, YES);
    } else {
        cell.textLabel.text = @"Компактные отступы дока";
        cell.detailTextLabel.text = @"Более узкая и аккуратная капсула вкладок";
        sw.tag = 3; sw.on = M420Bool(k420CompactDock, NO);
    }
    cell.accessoryView = sw;
    return cell;
}
- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420FloatingTabBar, sw.isOn);
    else if (sw.tag == 2) M420SetBool(k420GlassLens, sw.isOn);
    else M420SetBool(k420CompactDock, sw.isOn);
}
@end

@interface Mod420PlayerVC : UITableViewController
@end

@implementation Mod420PlayerVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Плеер";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 2; }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = M420AccentColor();
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Плавающий капсульный мини-плеер";
        cell.detailTextLabel.text = @"Стеклянная пилюля над нижней панелью (iOS 26)";
        sw.tag = 1; sw.on = M420Bool(k420CapsuleMiniPlayer, YES);
    } else {
        cell.textLabel.text = @"Свечение мини-плеера";
        cell.detailTextLabel.text = @"Мягкая цветная тень в тон выбранной темы";
        sw.tag = 2; sw.on = M420Bool(k420MiniPlayerGlow, YES);
    }
    cell.accessoryView = sw;
    return cell;
}
- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420CapsuleMiniPlayer, sw.isOn);
    else M420SetBool(k420MiniPlayerGlow, sw.isOn);
}
@end

#pragma mark - Sub-Settings: Lyrics (Live Preview + Style Chips)

@interface Mod420LyricsVC : UITableViewController
@property (nonatomic, strong) UILabel *previewActiveLine;
@property (nonatomic, strong) UILabel *previewNextLine;
@property (nonatomic, strong) UILabel *previewFarLine;
@property (nonatomic, strong) NSArray<UIButton *> *chipButtons;
@end

@implementation Mod420LyricsVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Lyrics";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
    self.tableView.tableHeaderView = [self buildLyricsHeader];
    [self refreshPreview];
}

- (UIView *)buildLyricsHeader {
    CGFloat w = UIScreen.mainScreen.bounds.size.width;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 240.0)];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16.0, 10.0, w - 32.0, 152.0)];
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    card.layer.cornerRadius = 20.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 0.75;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;
    card.clipsToBounds = YES;

    self.previewActiveLine = [[UILabel alloc] initWithFrame:CGRectMake(20.0, 22.0, card.bounds.size.width - 40.0, 38.0)];
    self.previewActiveLine.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewActiveLine.text = @"we sing it louder";
    self.previewActiveLine.textColor = [UIColor whiteColor];

    self.previewNextLine = [[UILabel alloc] initWithFrame:CGRectMake(20.0, 66.0, card.bounds.size.width - 40.0, 34.0)];
    self.previewNextLine.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewNextLine.text = @"all the way home";

    self.previewFarLine = [[UILabel alloc] initWithFrame:CGRectMake(20.0, 104.0, card.bounds.size.width - 40.0, 30.0)];
    self.previewFarLine.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewFarLine.text = @"under neon city lights";

    [card addSubview:self.previewActiveLine];
    [card addSubview:self.previewNextLine];
    [card addSubview:self.previewFarLine];
    [header addSubview:card];

    UIScrollView *chipsScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 174.0, w, 46.0)];
    chipsScroll.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    chipsScroll.showsHorizontalScrollIndicator = NO;
    chipsScroll.contentInset = UIEdgeInsetsMake(0, 16.0, 0, 16.0);

    NSArray<NSString *> *titles = @[@"Apple Music", @"Large", @"Compact", @"Calm"];
    NSMutableArray<UIButton *> *btns = [NSMutableArray array];
    CGFloat x = 0;
    for (NSInteger i = 0; i < (NSInteger)titles.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.tag = i;
        [b setTitle:titles[i] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:15.0 weight:UIFontWeightSemibold];
        CGSize sz = [titles[i] sizeWithAttributes:@{NSFontAttributeName: b.titleLabel.font}];
        CGFloat bw = sz.width + 34.0;
        b.frame = CGRectMake(x, 4.0, bw, 38.0);
        b.layer.cornerRadius = 19.0;
        b.layer.cornerCurve = kCACornerCurveContinuous;
        [b addTarget:self action:@selector(chipTapped:) forControlEvents:UIControlEventTouchUpInside];
        [chipsScroll addSubview:b];
        [btns addObject:b];
        x += bw + 10.0;
    }
    chipsScroll.contentSize = CGSizeMake(x, 46.0);
    self.chipButtons = btns;
    [header addSubview:chipsScroll];

    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20.0, 222.0, w - 40.0, 16.0)];
    hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    hint.text = @"Стиль текстов применяется сразу при открытии Lyrics в плеере.";
    hint.font = [UIFont systemFontOfSize:12.0];
    hint.textColor = [UIColor secondaryLabelColor];
    [header addSubview:hint];

    return header;
}

- (void)chipTapped:(UIButton *)sender {
    M420FireSelectionHaptic();
    M420SetInt(k420LyricsPreset, sender.tag);
    [UIView animateWithDuration:0.25 animations:^{
        [self refreshPreview];
    }];
}

- (void)refreshPreview {
    NSInteger preset = M420Int(k420LyricsPreset, 0);
    CGFloat scale = M420Float(k420LyricsScale, 1.05);
    BOOL glow = M420Bool(k420LyricsGlow, YES);
    BOOL dim = M420Bool(k420LyricsDimInactive, YES);
    BOOL center = M420Bool(k420LyricsCenter, NO);
    UIColor *accent = M420AccentColor();

    CGFloat baseSize = 24.0;
    UIFontWeight weight = UIFontWeightBold;
    if (preset == 1) { baseSize = 29.0; weight = UIFontWeightHeavy; }
    else if (preset == 2) { baseSize = 20.0; weight = UIFontWeightSemibold; }
    else if (preset == 3) { baseSize = 22.0; weight = UIFontWeightMedium; }

    self.previewActiveLine.font = [UIFont systemFontOfSize:baseSize * scale weight:weight];
    self.previewNextLine.font = [UIFont systemFontOfSize:(baseSize - 2.0) * scale weight:weight];
    self.previewFarLine.font = [UIFont systemFontOfSize:(baseSize - 4.0) * scale weight:UIFontWeightMedium];

    NSTextAlignment align = center ? NSTextAlignmentCenter : NSTextAlignmentLeft;
    self.previewActiveLine.textAlignment = align;
    self.previewNextLine.textAlignment = align;
    self.previewFarLine.textAlignment = align;

    self.previewNextLine.textColor = [UIColor colorWithWhite:1.0 alpha:dim ? 0.34 : 0.62];
    self.previewFarLine.textColor = [UIColor colorWithWhite:1.0 alpha:dim ? 0.16 : 0.40];

    if (glow) {
        self.previewActiveLine.layer.shadowColor = [UIColor whiteColor].CGColor;
        self.previewActiveLine.layer.shadowRadius = 8.0;
        self.previewActiveLine.layer.shadowOpacity = 0.55;
        self.previewActiveLine.layer.shadowOffset = CGSizeZero;
    } else {
        self.previewActiveLine.layer.shadowOpacity = 0.0;
    }

    for (UIButton *b in self.chipButtons) {
        BOOL selected = (b.tag == preset);
        b.backgroundColor = selected ? accent : [UIColor colorWithWhite:0.18 alpha:1.0];
        [b setTitleColor:(selected ? [UIColor blackColor] : [UIColor whiteColor]) forState:UIControlStateNormal];
    }
}

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 4; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    UIColor *accent = M420AccentColor();

    if (ip.row == 3) {
        cell.textLabel.text = [NSString stringWithFormat:@"Масштаб шрифта: %.0f%%", M420Float(k420LyricsScale, 1.05) * 100.0];
        UISlider *slider = [[UISlider alloc] initWithFrame:CGRectMake(0, 0, 140.0, 30.0)];
        slider.minimumValue = 0.85f;
        slider.maximumValue = 1.30f;
        slider.value = (float)M420Float(k420LyricsScale, 1.05);
        slider.minimumTrackTintColor = accent;
        [slider addTarget:self action:@selector(onSlider:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = slider;
        return cell;
    }

    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = accent;
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Свечение активной строки";
        cell.detailTextLabel.text = @"Мягкий эффект Apple Music Glow";
        sw.tag = 1; sw.on = M420Bool(k420LyricsGlow, YES);
    } else if (ip.row == 1) {
        cell.textLabel.text = @"Приглушать неактивные строки";
        cell.detailTextLabel.text = @"Фокус на текущей строчке песни";
        sw.tag = 2; sw.on = M420Bool(k420LyricsDimInactive, YES);
    } else {
        cell.textLabel.text = @"Выравнивание по центру";
        cell.detailTextLabel.text = @"По умолчанию — по левому краю как в Apple Music";
        sw.tag = 3; sw.on = M420Bool(k420LyricsCenter, NO);
    }
    cell.accessoryView = sw;
    return cell;
}

- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420LyricsGlow, sw.isOn);
    else if (sw.tag == 2) M420SetBool(k420LyricsDimInactive, sw.isOn);
    else M420SetBool(k420LyricsCenter, sw.isOn);
    [self refreshPreview];
}

- (void)onSlider:(UISlider *)sl {
    M420SetFloat(k420LyricsScale, sl.value);
    [self refreshPreview];
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:3 inSection:0]];
    cell.textLabel.text = [NSString stringWithFormat:@"Масштаб шрифта: %.0f%%", sl.value * 100.0];
}

@end

#pragma mark - Sub-Settings: Anti-Ads & Playback

@interface Mod420PlaybackVC : UITableViewController
@end

@implementation Mod420PlaybackVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Антиреклама и Свобода";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return (s == 0) ? 4 : 3; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    return (s == 0) ? @"Модули защиты" : @"Статистика текущей сессии";
}
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    if (s == 1) {
        return @"На самых новых сборках Spotify (9.x) сервер может дополнительно проверять Protobuf-лицензию. Для 100% On-Demand на Free-аккаунте можно вшить Mode420.dylib вместе с EeveeSpotify.dylib.";
    }
    return nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 1) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        if (ip.row == 0) {
            c.textLabel.text = @"Заблокировано рекламных запросов";
            c.detailTextLabel.text = [NSString stringWithFormat:@"%ld", (long)gM420BlockedAdsCount];
        } else if (ip.row == 1) {
            c.textLabel.text = @"Патчено bootstrap-ответов";
            c.detailTextLabel.text = [NSString stringWithFormat:@"%ld", (long)gM420PatchedPacketsCount];
        } else {
            c.textLabel.text = @"Скрыто окон Premium";
            c.detailTextLabel.text = [NSString stringWithFormat:@"%ld", (long)gM420BlockedUpsellsCount];
        }
        c.detailTextLabel.textColor = M420AccentColor();
        return c;
    }

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = M420AccentColor();
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Антиреклама (No Ads)";
        cell.detailTextLabel.text = @"Блокировка рекламных серверов и SPTAdsManager";
        sw.tag = 1; sw.on = M420Bool(k420NoAds, YES);
    } else if (ip.row == 1) {
        cell.textLabel.text = @"Бесконечные скипы и перемотка";
        cell.detailTextLabel.text = @"Снятие клиентских ограничений плеера";
        sw.tag = 2; sw.on = M420Bool(k420UnlimitedSkips, YES);
    } else if (ip.row == 2) {
        cell.textLabel.text = @"On-Demand Protobuf-патч";
        cell.detailTextLabel.text = @"Патч флагов on-demand, shuffle и high-bitrate";
        sw.tag = 3; sw.on = M420Bool(k420OnDemand, YES);
    } else {
        cell.textLabel.text = @"Авто-скрытие шторок Premium";
        cell.detailTextLabel.text = @"Блокирует всплывающие окна «Получить Premium»";
        sw.tag = 4; sw.on = M420Bool(k420HideUpsells, YES);
    }
    cell.accessoryView = sw;
    return cell;
}
- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420NoAds, sw.isOn);
    else if (sw.tag == 2) M420SetBool(k420UnlimitedSkips, sw.isOn);
    else if (sw.tag == 3) M420SetBool(k420OnDemand, sw.isOn);
    else M420SetBool(k420HideUpsells, sw.isOn);
}
@end

#pragma mark - Sub-Settings: Haptics, Screen & Triggers

@interface Mod420ExtrasVC : UITableViewController
@end

@implementation Mod420ExtrasVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Отклик и экран";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 5; }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.row == 1) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        NSArray *levels = @[@"Лёгкая", @"Средняя", @"Чёткая (Rigid)"];
        NSInteger lvl = M420Int(k420HapticsStrength, 0);
        c.textLabel.text = @"Сила вибрации";
        c.detailTextLabel.text = levels[(lvl >= 0 && lvl < 3) ? lvl : 0];
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return c;
    }

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = M420AccentColor();
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    if (ip.row == 0) {
        cell.textLabel.text = @"Тактильный отклик (Haptics)";
        cell.detailTextLabel.text = @"Вибрация на кнопках и линзе дока";
        sw.tag = 1; sw.on = M420Bool(k420Haptics, YES);
    } else if (ip.row == 2) {
        cell.textLabel.text = @"Не гасить экран";
        cell.detailTextLabel.text = @"Удобно в машине и при просмотре текстов";
        sw.tag = 2; sw.on = M420Bool(k420KeepAwake, NO);
    } else if (ip.row == 3) {
        cell.textLabel.text = @"Открывать «420» встряхиванием";
        cell.detailTextLabel.text = @"Встряхните iPhone в любом месте Spotify";
        sw.tag = 3; sw.on = M420Bool(k420ShakeMenu, YES);
    } else {
        cell.textLabel.text = @"Плавающая кнопка «420» на экране";
        cell.detailTextLabel.text = @"Перетаскиваемая стеклянная иконка быстрого доступа";
        sw.tag = 4; sw.on = M420Bool(k420FloatingQuickBtn, NO);
    }
    cell.accessoryView = sw;
    return cell;
}
- (void)onSwitch:(UISwitch *)sw {
    M420FireImpactHaptic();
    if (sw.tag == 1) M420SetBool(k420Haptics, sw.isOn);
    else if (sw.tag == 2) { M420SetBool(k420KeepAwake, sw.isOn); M420ApplyKeepAwake(); }
    else if (sw.tag == 3) M420SetBool(k420ShakeMenu, sw.isOn);
    else if (sw.tag == 4) { M420SetBool(k420FloatingQuickBtn, sw.isOn); [[Mod420Presenter shared] syncFloatingButton]; }
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.row != 1) return;
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Сила виброотклика" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray *levels = @[@"Лёгкая", @"Средняя", @"Чёткая (Rigid)"];
    for (NSInteger i = 0; i < 3; i++) {
        [sheet addAction:[UIAlertAction actionWithTitle:levels[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            M420SetInt(k420HapticsStrength, i);
            M420FireImpactHaptic();
            [self.tableView reloadData];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}
@end

#pragma mark - Main Settings Hub: 420

@interface Mod420MainSettingsVC : UITableViewController
@end

@implementation Mod420MainSettingsVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"420";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                             target:self
                             action:@selector(closeSelf)];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.view.tintColor = M420AccentColor();
    [self.tableView reloadData];
}

- (void)closeSelf {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 4; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    if (s == 0) return 3;
    if (s == 1) return 3;
    if (s == 2) return 2;
    return 3;
}

- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    if (s == 0) return @"Некоторые изменения интерфейса полностью вступят в силу после перезапуска Spotify.";
    if (s == 3) return @"420 Mod v4.0 • Liquid Glass Edition";
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    UIColor *accent = M420AccentColor();
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    if (ip.section == 0) {
        if (ip.row == 0) {
            cell.textLabel.text = @"Redesigned UI";
            cell.imageView.image = M420BadgeIcon(@"sparkles", [UIColor colorWithRed:0.42 green:0.35 blue:0.96 alpha:1.0]);
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *sw = [[UISwitch alloc] init];
            sw.onTintColor = accent;
            sw.on = M420Bool(k420Enabled, YES);
            [sw addTarget:self action:@selector(onMainToggle:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else if (ip.row == 1) {
            cell.textLabel.text = @"Внешний вид";
            cell.imageView.image = M420BadgeIcon(@"paintpalette.fill", [UIColor colorWithRed:0.95 green:0.25 blue:0.55 alpha:1.0]);
            NSArray *names = M420ThemeNames();
            NSInteger idx = M420Int(k420AccentIndex, 0);
            cell.detailTextLabel.text = names[(idx >= 0 && idx < (NSInteger)names.count) ? idx : 0];
        } else {
            cell.textLabel.text = @"Нижняя панель (Tab Bar)";
            cell.imageView.image = M420BadgeIcon(@"dock.rectangle", [UIColor colorWithRed:0.45 green:0.45 blue:0.50 alpha:1.0]);
            cell.detailTextLabel.text = M420Bool(k420FloatingTabBar, YES) ? @"Liquid" : @"Обычная";
        }
    } else if (ip.section == 1) {
        if (ip.row == 0) {
            cell.textLabel.text = @"Плеер и мини-плеер";
            cell.imageView.image = M420BadgeIcon(@"play.fill", [UIColor colorWithRed:0.98 green:0.22 blue:0.30 alpha:1.0]);
        } else if (ip.row == 1) {
            cell.textLabel.text = @"Lyrics (Тексты песен)";
            cell.imageView.image = M420BadgeIcon(@"quote.bubble.fill", [UIColor colorWithRed:1.00 green:0.58 blue:0.00 alpha:1.0]);
            NSArray *p = @[@"Apple Music", @"Large", @"Compact", @"Calm"];
            NSInteger idx = M420Int(k420LyricsPreset, 0);
            cell.detailTextLabel.text = p[(idx >= 0 && idx < 4) ? idx : 0];
        } else {
            cell.textLabel.text = @"Антиреклама и Свобода";
            cell.imageView.image = M420BadgeIcon(@"shield.lefthalf.filled", [UIColor colorWithRed:0.18 green:0.80 blue:0.44 alpha:1.0]);
            cell.detailTextLabel.text = M420Bool(k420NoAds, YES) ? @"Вкл" : @"Выкл";
        }
    } else if (ip.section == 2) {
        if (ip.row == 0) {
            cell.textLabel.text = @"Отклик и экран";
            cell.imageView.image = M420BadgeIcon(@"hand.tap.fill", [UIColor colorWithRed:0.35 green:0.34 blue:0.84 alpha:1.0]);
        } else {
            cell.textLabel.text = @"Таймер сна";
            cell.imageView.image = M420BadgeIcon(@"moon.zzz.fill", [UIColor colorWithRed:0.19 green:0.69 blue:0.78 alpha:1.0]);
            NSInteger mins = [Mod420SleepTimer shared].remainingMinutes;
            cell.detailTextLabel.text = (mins > 0) ? [NSString stringWithFormat:@"%ld мин", (long)mins] : @"Выкл";
            if (mins > 0) cell.detailTextLabel.textColor = accent;
        }
    } else {
        cell.accessoryType = UITableViewCellAccessoryNone;
        if (ip.row == 0) {
            cell.textLabel.text = @"Очистить кэш Spotify";
            cell.detailTextLabel.text = M420FormattedCacheSize();
            cell.imageView.image = M420BadgeIcon(@"trash.fill", [UIColor systemOrangeColor]);
        } else if (ip.row == 1) {
            cell.textLabel.text = @"Экспорт / Импорт конфига";
            cell.imageView.image = M420BadgeIcon(@"square.and.arrow.up.on.square.fill", [UIColor systemBlueColor]);
        } else {
            cell.textLabel.text = @"Перезапустить Spotify";
            cell.textLabel.textColor = accent;
            cell.imageView.image = M420BadgeIcon(@"arrow.clockwise", accent);
        }
    }
    return cell;
}

- (void)onMainToggle:(UISwitch *)sw {
    M420FireImpactHaptic();
    M420SetBool(k420Enabled, sw.isOn);
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    M420FireSelectionHaptic();

    if (ip.section == 0) {
        if (ip.row == 1) [self.navigationController pushViewController:[[Mod420AppearanceVC alloc] init] animated:YES];
        else if (ip.row == 2) [self.navigationController pushViewController:[[Mod420TabBarVC alloc] init] animated:YES];
    } else if (ip.section == 1) {
        if (ip.row == 0) [self.navigationController pushViewController:[[Mod420PlayerVC alloc] init] animated:YES];
        else if (ip.row == 1) [self.navigationController pushViewController:[[Mod420LyricsVC alloc] init] animated:YES];
        else [self.navigationController pushViewController:[[Mod420PlaybackVC alloc] init] animated:YES];
    } else if (ip.section == 2) {
        if (ip.row == 0) {
            [self.navigationController pushViewController:[[Mod420ExtrasVC alloc] init] animated:YES];
        } else {
            UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Таймер сна 420"
                                                                           message:@"Spotify автоматически закроется по истечении времени"
                                                                    preferredStyle:UIAlertControllerStyleActionSheet];
            for (NSNumber *m in @[@15, @30, @45, @60]) {
                [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Через %@ минут", m]
                                                          style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction *a) {
                    [[Mod420SleepTimer shared] startWithMinutes:m.integerValue];
                    [self.tableView reloadData];
                }]];
            }
            if ([Mod420SleepTimer shared].remainingMinutes > 0) {
                [sheet addAction:[UIAlertAction actionWithTitle:@"Отключить таймер" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
                    [[Mod420SleepTimer shared] cancel];
                    [self.tableView reloadData];
                }]];
            }
            [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
            [self presentViewController:sheet animated:YES completion:nil];
        }
    } else if (ip.section == 3) {
        if (ip.row == 0) {
            NSString *cacheDir = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
            NSFileManager *fm = [NSFileManager defaultManager];
            for (NSString *item in [fm contentsOfDirectoryAtPath:cacheDir error:nil]) {
                [fm removeItemAtPath:[cacheDir stringByAppendingPathComponent:item] error:nil];
            }
            [self.tableView reloadData];
            UIAlertController *ok = [UIAlertController alertControllerWithTitle:@"Кэш очищен"
                                                                        message:@"Временные файлы Spotify удалены."
                                                                 preferredStyle:UIAlertControllerStyleAlert];
            [ok addAction:[UIAlertAction actionWithTitle:@"ОК" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:ok animated:YES completion:nil];
        } else if (ip.row == 1) {
            [self handleConfigTransfer];
        } else {
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Перезапустить Spotify?"
                                                                           message:@"Приложение закроется. Откройте его снова для применения всех настроек 420."
                                                                    preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
            [alert addAction:[UIAlertAction actionWithTitle:@"Перезапустить" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
                exit(0);
            }]];
            [self presentViewController:alert animated:YES completion:nil];
        }
    }
}

- (void)handleConfigTransfer {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Конфигурация 420" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Скопировать настройки (JSON)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        NSDictionary *all = [[NSUserDefaults standardUserDefaults] dictionaryRepresentation];
        for (NSString *k in all) {
            if ([k hasPrefix:@"m420_v4_"]) dict[k] = all[k];
        }
        NSData *json = [NSJSONSerialization dataWithJSONObject:dict options:0 error:nil];
        if (json) {
            UIPasteboard.generalPasteboard.string = [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding];
        }
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Импортировать из буфера обмена" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSString *str = UIPasteboard.generalPasteboard.string;
        if (!str) return;
        NSData *data = [str dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if ([dict isKindOfClass:[NSDictionary class]]) {
            NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
            for (NSString *k in dict) {
                if ([k hasPrefix:@"m420_v4_"]) [ud setObject:dict[k] forKey:k];
            }
            [ud synchronize];
            [self.tableView reloadData];
        }
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

@end

#pragma mark - Presenter Implementation

@implementation Mod420Presenter {
    Mod420FloatingButton *_floatingBtn;
}

+ (instancetype)shared {
    static Mod420Presenter *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[Mod420Presenter alloc] init]; });
    return inst;
}

- (UIWindow *)activeKeyWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                if (w.isKeyWindow) return w;
            }
        }
    }
    return nil;
}

- (UIViewController *)topViewController {
    UIViewController *vc = [self activeKeyWindow].rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    return vc;
}

- (void)openSettings {
    UIViewController *top = [self topViewController];
    if (!top || M420IsOwnController(top)) return;

    Mod420MainSettingsVC *root = [[Mod420MainSettingsVC alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:root];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    nav.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    [top presentViewController:nav animated:YES completion:nil];
}

- (void)syncFloatingButton {
    dispatch_async(dispatch_get_main_queue(), ^{
        BOOL show = M420Bool(k420FloatingQuickBtn, NO);
        if (show) {
            UIWindow *w = [self activeKeyWindow];
            if (!w) return;
            if (!self->_floatingBtn) {
                self->_floatingBtn = [[Mod420FloatingButton alloc] init];
            }
            [self->_floatingBtn setTitleColor:M420AccentColor() forState:UIControlStateNormal];
            if (self->_floatingBtn.superview != w) {
                [w addSubview:self->_floatingBtn];
            }
            [w bringSubviewToFront:self->_floatingBtn];
        } else {
            [self->_floatingBtn removeFromSuperview];
        }
    });
}

@end

#pragma mark - Interactive Liquid Glass Floating Dock & Sliding Lens

@interface Mod420GlassDockController : NSObject
@property (nonatomic, weak) UIView *targetBar;
@property (nonatomic, strong) UIView *dockPill;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CAGradientLayer *sheenLayer;
@property (nonatomic, strong) UIView *lensView;
@property (nonatomic, strong) UIVisualEffectView *lensBlur;
@property (nonatomic, strong) UIPanGestureRecognizer *panGR;
@property (nonatomic, assign) NSInteger selectedIndex;
@property (nonatomic, assign) NSInteger lastHoveredIndex;
@property (nonatomic, assign) NSInteger tabCount;
- (instancetype)initWithTabBar:(UIView *)tabBar;
- (void)layout;
- (void)moveLensToIndex:(NSInteger)index animated:(BOOL)animated;
@end

static const void *kM420DockAssocKey = &kM420DockAssocKey;

@implementation Mod420GlassDockController

- (instancetype)initWithTabBar:(UIView *)tabBar {
    self = [super init];
    if (self) {
        _targetBar = tabBar;
        _selectedIndex = 0;
        _lastHoveredIndex = -1;
        _tabCount = 4;

        _dockPill = [[UIView alloc] init];
        _dockPill.tag = 420101;
        _dockPill.userInteractionEnabled = NO;
        _dockPill.layer.cornerCurve = kCACornerCurveContinuous;
        _dockPill.layer.shadowColor = [UIColor blackColor].CGColor;
        _dockPill.layer.shadowOpacity = 0.50;
        _dockPill.layer.shadowRadius = 18.0;
        _dockPill.layer.shadowOffset = CGSizeMake(0, 6);

        _blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:M420BlurStyle()]];
        _blurView.userInteractionEnabled = NO;
        _blurView.layer.cornerCurve = kCACornerCurveContinuous;
        _blurView.clipsToBounds = YES;
        _blurView.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.42];
        _blurView.layer.borderWidth = 0.85;
        _blurView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;

        _sheenLayer = [CAGradientLayer layer];
        _sheenLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.16].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.02].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.08].CGColor
        ];
        _sheenLayer.locations = @[@0.0, @0.45, @1.0];
        [_blurView.contentView.layer addSublayer:_sheenLayer];
        [_dockPill addSubview:_blurView];

        _lensView = [[UIView alloc] init];
        _lensView.tag = 420102;
        _lensView.userInteractionEnabled = NO;
        _lensView.layer.cornerCurve = kCACornerCurveContinuous;
        _lensView.layer.borderWidth = 1.0;
        _lensView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.32].CGColor;
        _lensView.layer.shadowColor = [UIColor whiteColor].CGColor;
        _lensView.layer.shadowOpacity = 0.16;
        _lensView.layer.shadowRadius = 8.0;
        _lensView.layer.shadowOffset = CGSizeZero;
        _lensView.clipsToBounds = YES;

        _lensBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialLight]];
        _lensBlur.alpha = 0.24;
        _lensBlur.userInteractionEnabled = NO;
        [_lensView addSubview:_lensBlur];
        [_dockPill addSubview:_lensView];

        [tabBar insertSubview:_dockPill atIndex:0];

        _panGR = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        _panGR.cancelsTouchesInView = NO;
        _panGR.delaysTouchesBegan = NO;
        [tabBar addGestureRecognizer:_panGR];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(refreshTheme)
                                                     name:kM420ThemeChangedNotif
                                                   object:nil];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)refreshTheme {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.blurView.effect = [UIBlurEffect effectWithStyle:M420BlurStyle()];
        self.lensView.backgroundColor = [M420AccentColor() colorWithAlphaComponent:0.16];
        [self layout];
    });
}

- (NSArray<UIView *> *)discoverTabSlots {
    UIView *bar = self.targetBar;
    if (!bar) return @[];
    NSMutableArray<UIView *> *slots = [NSMutableArray array];
    for (UIView *sub in bar.subviews) {
        if (sub.hidden || sub.alpha < 0.05) continue;
        if (sub.tag == 420101 || sub.tag == 420102) continue;
        NSString *cls = NSStringFromClass([sub class]).lowercaseString;
        if ([cls containsString:@"background"] || [cls containsString:@"shadow"] || [cls containsString:@"visualeffect"]) continue;
        if (sub.bounds.size.width >= 36.0 && sub.bounds.size.width <= bar.bounds.size.width * 0.45 &&
            sub.bounds.size.height >= 28.0) {
            [slots addObject:sub];
        }
    }
    if (slots.count >= 2 && slots.count <= 6) {
        [slots sortUsingComparator:^NSComparisonResult(UIView *a, UIView *b) {
            return (a.frame.origin.x < b.frame.origin.x) ? NSOrderedAscending : NSOrderedDescending;
        }];
        return slots;
    }
    return @[];
}

- (void)layout {
    UIView *bar = self.targetBar;
    if (!bar) return;

    BOOL showDock = M420Bool(k420Enabled, YES) && M420Bool(k420FloatingTabBar, YES);
    self.dockPill.hidden = !showDock;
    self.panGR.enabled = showDock && M420Bool(k420GlassLens, YES);
    if (!showDock) return;

    CGFloat safeBottom = bar.safeAreaInsets.bottom;
    CGFloat horizInset = M420Bool(k420CompactDock, NO) ? 20.0 : 12.0;
    CGFloat contentH = bar.bounds.size.height - safeBottom;
    CGFloat pillH = MAX(52.0, MIN(64.0, contentH + 4.0));
    CGFloat pillW = MAX(200.0, bar.bounds.size.width - horizInset * 2.0);
    CGFloat pillY = MAX(0.0, (contentH - pillH) / 2.0);

    CGRect targetFrame = CGRectMake(horizInset, pillY, pillW, pillH);
    if (fabs(self.dockPill.frame.size.width - targetFrame.size.width) > 0.5 ||
        fabs(self.dockPill.frame.size.height - targetFrame.size.height) > 0.5 ||
        fabs(self.dockPill.frame.origin.y - targetFrame.origin.y) > 0.5) {
        self.dockPill.frame = targetFrame;
        self.dockPill.layer.cornerRadius = pillH / 2.0;
        self.blurView.frame = self.dockPill.bounds;
        self.blurView.layer.cornerRadius = pillH / 2.0;
        self.sheenLayer.frame = self.blurView.bounds;
    }

    if ([bar isKindOfClass:[UITabBar class]]) {
        UITabBar *tb = (UITabBar *)bar;
        self.tabCount = MAX(2, (NSInteger)tb.items.count);
        if (tb.selectedItem) {
            NSUInteger idx = [tb.items indexOfObject:tb.selectedItem];
            if (idx != NSNotFound) self.selectedIndex = (NSInteger)idx;
        }
    } else {
        NSArray *slots = [self discoverTabSlots];
        if (slots.count >= 2) self.tabCount = (NSInteger)slots.count;
    }

    self.lensView.hidden = !M420Bool(k420GlassLens, YES);
    self.lensView.backgroundColor = [M420AccentColor() colorWithAlphaComponent:0.16];
    if (self.panGR.state == UIGestureRecognizerStatePossible) {
        [self moveLensToIndex:self.selectedIndex animated:NO];
    }

    if (bar.subviews.firstObject != self.dockPill) {
        [bar sendSubviewToBack:self.dockPill];
    }
}

- (CGRect)lensFrameForCenterX:(CGFloat)centerX {
    CGFloat dockW = self.dockPill.bounds.size.width;
    CGFloat dockH = self.dockPill.bounds.size.height;
    CGFloat slotW = dockW / (CGFloat)MAX(1, self.tabCount);
    CGFloat lensW = MAX(58.0, slotW - 10.0);
    CGFloat lensH = MAX(42.0, dockH - 10.0);
    CGFloat clampedX = MAX(lensW / 2.0 + 5.0, MIN(dockW - lensW / 2.0 - 5.0, centerX));
    return CGRectMake(clampedX - lensW / 2.0, (dockH - lensH) / 2.0, lensW, lensH);
}

- (void)moveLensToIndex:(NSInteger)index animated:(BOOL)animated {
    if (self.tabCount < 1) return;
    index = MAX(0, MIN(self.tabCount - 1, index));
    self.selectedIndex = index;

    CGFloat slotW = self.dockPill.bounds.size.width / (CGFloat)self.tabCount;
    CGFloat cx = slotW * ((CGFloat)index + 0.5);
    CGRect f = [self lensFrameForCenterX:cx];

    void (^apply)(void) = ^{
        self.lensView.transform = CGAffineTransformIdentity;
        self.lensView.frame = f;
        self.lensView.layer.cornerRadius = f.size.height / 2.0;
        self.lensBlur.frame = self.lensView.bounds;
    };

    if (animated) {
        [UIView animateWithDuration:0.38
                              delay:0
             usingSpringWithDamping:0.72
              initialSpringVelocity:0.65
                            options:UIViewAnimationOptionAllowUserInteraction
                         animations:apply
                         completion:nil];
    } else {
        apply();
    }
}

- (void)activateTabAtIndex:(NSInteger)idx {
    UIView *bar = self.targetBar;
    if (!bar) return;

    if ([bar isKindOfClass:[UITabBar class]]) {
        UITabBar *tb = (UITabBar *)bar;
        if (idx >= 0 && idx < (NSInteger)tb.items.count) {
            UIResponder *resp = tb.nextResponder;
            while (resp && ![resp isKindOfClass:[UITabBarController class]]) {
                resp = resp.nextResponder;
            }
            if ([resp isKindOfClass:[UITabBarController class]]) {
                ((UITabBarController *)resp).selectedIndex = (NSUInteger)idx;
                return;
            }
            if ([tb.delegate respondsToSelector:@selector(tabBar:didSelectItem:)]) {
                [tb.delegate tabBar:tb didSelectItem:tb.items[(NSUInteger)idx]];
            }
        }
        return;
    }

    NSArray<UIView *> *slots = [self discoverTabSlots];
    if (idx >= 0 && idx < (NSInteger)slots.count) {
        UIView *slot = slots[(NSUInteger)idx];
        if ([slot isKindOfClass:[UIControl class]]) {
            [(UIControl *)slot sendActionsForControlEvents:UIControlEventTouchUpInside];
            return;
        }
        for (UIView *sub in slot.subviews) {
            if ([sub isKindOfClass:[UIControl class]]) {
                [(UIControl *)sub sendActionsForControlEvents:UIControlEventTouchUpInside];
                return;
            }
        }
    }
}

- (void)handlePan:(UIPanGestureRecognizer *)gr {
    if (!M420Bool(k420GlassLens, YES)) return;
    CGPoint pt = [gr locationInView:self.dockPill];
    CGFloat slotW = self.dockPill.bounds.size.width / (CGFloat)MAX(1, self.tabCount);
    NSInteger hovered = MAX(0, MIN(self.tabCount - 1, (NSInteger)floor(pt.x / MAX(1.0, slotW))));

    if (gr.state == UIGestureRecognizerStateBegan) {
        self.lastHoveredIndex = hovered;
        M420FireSelectionHaptic();
        [UIView animateWithDuration:0.20 animations:^{
            self.lensView.transform = CGAffineTransformMakeScale(1.12, 1.10);
            self.lensBlur.alpha = 0.42;
            self.lensView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.55].CGColor;
        }];
    } else if (gr.state == UIGestureRecognizerStateChanged) {
        CGRect f = [self lensFrameForCenterX:pt.x];
        self.lensView.center = CGPointMake(CGRectGetMidX(f), CGRectGetMidY(f));
        if (hovered != self.lastHoveredIndex) {
            self.lastHoveredIndex = hovered;
            M420FireSelectionHaptic();
            [self activateTabAtIndex:hovered];
        }
    } else if (gr.state == UIGestureRecognizerStateEnded || gr.state == UIGestureRecognizerStateCancelled) {
        [UIView animateWithDuration:0.35
                              delay:0
             usingSpringWithDamping:0.70
              initialSpringVelocity:0.6
                            options:UIViewAnimationOptionAllowUserInteraction
                         animations:^{
            self.lensBlur.alpha = 0.24;
            self.lensView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.32].CGColor;
        } completion:nil];
        [self moveLensToIndex:hovered animated:YES];
        [self activateTabAtIndex:hovered];
    }
}

@end

static Mod420GlassDockController *M420AttachDockIfNeeded(UIView *bar) {
    if (!bar) return nil;
    Mod420GlassDockController *ctrl = objc_getAssociatedObject(bar, kM420DockAssocKey);
    if (!ctrl) {
        ctrl = [[Mod420GlassDockController alloc] initWithTabBar:bar];
        objc_setAssociatedObject(bar, kM420DockAssocKey, ctrl, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return ctrl;
}

#pragma mark - Cached Class Role Classifier (Zero-Lag UI Styling)

static NSInteger M420ClassRole(Class cls) {
    static NSMutableDictionary<NSString *, NSNumber *> *cache = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ cache = [NSMutableDictionary dictionary]; });

    NSString *name = NSStringFromClass(cls);
    NSNumber *cached = cache[name];
    if (cached) return cached.integerValue;

    NSInteger role = 0; // 1 = custom tabBar, 2 = miniPlayer
    NSString *low = name.lowercaseString;
    if (![low hasPrefix:@"mod420"] && ![low hasPrefix:@"_ui"] && ![low hasPrefix:@"ui"]) {
        if ([low containsString:@"tabbar"] && ![low containsString:@"item"] && ![low containsString:@"controller"] && ![low containsString:@"button"]) {
            role = 1;
        } else if (([low containsString:@"nowplayingbar"] ||
                    [low containsString:@"miniplayer"] ||
                    [low containsString:@"playbar"]) &&
                   ![low containsString:@"controller"] &&
                   ![low containsString:@"button"] &&
                   ![low containsString:@"label"]) {
            role = 2;
        }
    }
    cache[name] = @(role);
    return role;
}

static void M420StyleCapsuleMiniPlayer(UIView *view) {
    if (!M420Bool(k420Enabled, YES) || !M420Bool(k420CapsuleMiniPlayer, YES)) return;
    CGFloat w = view.bounds.size.width;
    CGFloat h = view.bounds.size.height;
    if (w < 240.0 || h < 44.0 || h > 84.0) return;

    CGFloat radius = MIN(h / 2.0, 28.0);
    view.layer.cornerRadius = radius;
    view.layer.cornerCurve = kCACornerCurveContinuous;
    view.layer.borderWidth = 0.8;
    view.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.20].CGColor;
    view.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.45];

    if (M420Bool(k420MiniPlayerGlow, YES)) {
        view.layer.shadowColor = M420AccentColor().CGColor;
        view.layer.shadowOpacity = 0.28;
        view.layer.shadowRadius = 14.0;
        view.layer.shadowOffset = CGSizeMake(0, 4);
    } else {
        view.layer.shadowOpacity = 0.0;
    }

    UIVisualEffectView *blur = (UIVisualEffectView *)[view viewWithTag:420201];
    if (!blur) {
        blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:M420BlurStyle()]];
        blur.tag = 420201;
        blur.userInteractionEnabled = NO;
        blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        blur.clipsToBounds = YES;
        [view insertSubview:blur atIndex:0];
    }
    blur.frame = view.bounds;
    blur.layer.cornerRadius = radius;
    blur.layer.cornerCurve = kCACornerCurveContinuous;
}

#pragma mark - Lyrics Live Styler

static BOOL M420IsLyricsVC(UIViewController *vc) {
    if (!vc || M420IsOwnController(vc)) return NO;
    NSString *cls = NSStringFromClass([vc class]).lowercaseString;
    return ([cls containsString:@"lyrics"] && ![cls containsString:@"settings"]);
}

static void M420ApplyLyricsStylingToTree(UIView *view, NSInteger depth) {
    if (!view || depth > 7) return;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *lbl = (UILabel *)view;
        if (lbl.font.pointSize >= 16.0 && lbl.text.length > 0) {
            NSInteger preset = M420Int(k420LyricsPreset, 0);
            CGFloat scale = M420Float(k420LyricsScale, 1.05);
            UIFontWeight weight = UIFontWeightBold;
            CGFloat targetScale = scale;
            if (preset == 1) { weight = UIFontWeightHeavy; targetScale = scale * 1.15; }
            else if (preset == 2) { weight = UIFontWeightSemibold; targetScale = scale * 0.90; }
            else if (preset == 3) { weight = UIFontWeightMedium; targetScale = scale * 0.96; }

            CGFloat clampedSize = MAX(17.0, MIN(38.0, 22.0 * targetScale));
            lbl.font = [UIFont systemFontOfSize:clampedSize weight:weight];
            lbl.textAlignment = M420Bool(k420LyricsCenter, NO) ? NSTextAlignmentCenter : NSTextAlignmentLeft;

            CGFloat white = 0, alpha = 1.0;
            BOOL isBright = NO;
            if ([lbl.textColor getWhite:&white alpha:&alpha]) {
                isBright = (white > 0.85 && alpha > 0.80);
            }
            if (isBright && M420Bool(k420LyricsGlow, YES)) {
                lbl.layer.shadowColor = [UIColor whiteColor].CGColor;
                lbl.layer.shadowRadius = 7.0;
                lbl.layer.shadowOpacity = 0.45;
                lbl.layer.shadowOffset = CGSizeZero;
            } else {
                lbl.layer.shadowOpacity = 0.0;
                if (!isBright && M420Bool(k420LyricsDimInactive, YES)) {
                    lbl.alpha = 0.42;
                }
            }
        }
    }
    for (UIView *sub in view.subviews) {
        M420ApplyLyricsStylingToTree(sub, depth + 1);
    }
}

#pragma mark - Settings Injection & Premium Upsell Blocker

static BOOL M420IsSpotifySettingsVC(UIViewController *vc) {
    if (!vc || M420IsOwnController(vc)) return NO;
    NSString *cls = NSStringFromClass([vc class]).lowercaseString;
    if ([cls containsString:@"settings"] &&
        ![cls containsString:@"navigation"] &&
        ![cls containsString:@"alert"] &&
        ![cls containsString:@"popover"]) {
        return YES;
    }
    NSString *title = (vc.navigationItem.title ?: vc.title).lowercaseString;
    if (title && ([title isEqualToString:@"settings"] ||
                  [title isEqualToString:@"настройки"] ||
                  [title isEqualToString:@"параметры"] ||
                  [title isEqualToString:@"settings and privacy"] ||
                  [title isEqualToString:@"настройки и конфиденциальность"])) {
        return YES;
    }
    return NO;
}

static UITableView *M420FindTableView(UIView *view, NSInteger depth) {
    if (!view || depth > 3) return nil;
    if ([view isKindOfClass:[UITableView class]]) return (UITableView *)view;
    for (UIView *sub in view.subviews) {
        UITableView *found = M420FindTableView(sub, depth + 1);
        if (found) return found;
    }
    return nil;
}

static BOOL M420IsUpsellClass(UIViewController *vc) {
    if (!vc || M420IsOwnController(vc) || M420IsSpotifySettingsVC(vc)) return NO;
    NSString *cls = NSStringFromClass([vc class]).lowercaseString;
    return ([cls containsString:@"upsell"] ||
            [cls containsString:@"paywall"] ||
            [cls containsString:@"premiumsheet"] ||
            [cls containsString:@"premiummodal"] ||
            [cls containsString:@"freeupsell"] ||
            [cls containsString:@"pickandshufflemodal"]);
}

static BOOL M420ViewContainsUpsellText(UIView *view, NSInteger depth) {
    if (!view || depth > 6) return NO;
    NSString *text = nil;
    if ([view isKindOfClass:[UILabel class]]) text = ((UILabel *)view).text.lowercaseString;
    else if ([view isKindOfClass:[UIButton class]]) text = ((UIButton *)view).currentTitle.lowercaseString;

    if (text.length > 0) {
        if ([text containsString:@"хочешь управлять порядком треков"] ||
            [text containsString:@"управляй очередью треков"] ||
            [text containsString:@"получить premium"] ||
            [text containsString:@"попробовать premium"] ||
            [text containsString:@"месяца за 0"] ||
            [text containsString:@"месяцев за 0"] ||
            [text containsString:@"get premium"] ||
            [text containsString:@"try premium"] ||
            [text containsString:@"upgrade to premium"] ||
            [text containsString:@"discover premium"]) {
            return YES;
        }
    }
    for (UIView *sub in view.subviews) {
        if (M420ViewContainsUpsellText(sub, depth + 1)) return YES;
    }
    return NO;
}

static UIView *M420BuildSettingsBanner(CGFloat width) {
    UIColor *accent = M420AccentColor();
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 82.0)];
    container.tag = 42098;

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16.0, 10.0, width - 32.0, 62.0)];
    card.tag = 42097;
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.backgroundColor = [UIColor colorWithWhite:0.13 alpha:0.95];
    card.layer.cornerRadius = 16.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 0.9;
    card.layer.borderColor = [accent colorWithAlphaComponent:0.65].CGColor;

    UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectMake(14.0, 15.0, 32.0, 32.0)];
    icon.image = M420BadgeIcon(@"sparkles", accent);
    [card addSubview:icon];

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(58.0, 11.0, width - 120.0, 21.0)];
    titleLabel.text = @"420";
    titleLabel.font = [UIFont systemFontOfSize:17.0 weight:UIFontWeightBold];
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *subLabel = [[UILabel alloc] initWithFrame:CGRectMake(58.0, 33.0, width - 120.0, 16.0)];
    subLabel.text = @"Liquid Glass UI, Lyrics, темы и антиреклама";
    subLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular];
    subLabel.textColor = [UIColor colorWithWhite:0.70 alpha:1.0];
    subLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *chevron = [[UILabel alloc] initWithFrame:CGRectMake(width - 54.0, 18.0, 14.0, 26.0)];
    chevron.text = @"›";
    chevron.font = [UIFont systemFontOfSize:24.0 weight:UIFontWeightLight];
    chevron.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    chevron.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;

    [card addSubview:titleLabel];
    [card addSubview:subLabel];
    [card addSubview:chevron];
    [container addSubview:card];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
        initWithTarget:[Mod420Presenter shared]
                action:@selector(openSettings)];
    [card addGestureRecognizer:tap];
    card.userInteractionEnabled = YES;
    return container;
}

%hook UIViewController

- (void)presentViewController:(UIViewController *)vcToPresent animated:(BOOL)flag completion:(void (^)(void))completion {
    if (M420Bool(k420HideUpsells, YES) && M420IsUpsellClass(vcToPresent)) {
        gM420BlockedUpsellsCount += 1;
        if (completion) completion();
        return;
    }
    %orig;
}

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    M420ApplyKeepAwake();
    [[Mod420Presenter shared] syncFloatingButton];

    if (M420IsOwnController(self)) return;

    if (M420Bool(k420HideUpsells, YES) && self.presentingViewController != nil && !M420IsSpotifySettingsVC(self)) {
        if (M420IsUpsellClass(self) || M420ViewContainsUpsellText(self.view, 0)) {
            gM420BlockedUpsellsCount += 1;
            [self dismissViewControllerAnimated:NO completion:nil];
            return;
        }
    }

    if (M420Bool(k420Enabled, YES) && M420IsLyricsVC(self)) {
        M420ApplyLyricsStylingToTree(self.view, 0);
    }

    if (!M420IsSpotifySettingsVC(self)) return;

    if (self.navigationItem.rightBarButtonItem.tag != 42099) {
        UIBarButtonItem *btn = [[UIBarButtonItem alloc]
            initWithTitle:@"420"
                    style:UIBarButtonItemStylePlain
                   target:[Mod420Presenter shared]
                   action:@selector(openSettings)];
        btn.tag = 42099;
        btn.tintColor = M420AccentColor();
        self.navigationItem.rightBarButtonItem = btn;
    }

    UITableView *tv = M420FindTableView(self.view, 0);
    if (tv && !tv.tableHeaderView) {
        CGFloat w = tv.bounds.size.width > 0 ? tv.bounds.size.width : UIScreen.mainScreen.bounds.size.width;
        tv.tableHeaderView = M420BuildSettingsBanner(w);
    }
}

- (void)viewDidLayoutSubviews {
    %orig;
    if (M420Bool(k420Enabled, YES) && M420IsLyricsVC(self)) {
        M420ApplyLyricsStylingToTree(self.view, 0);
    }
}

%end

#pragma mark - Anti-Ads & Protobuf Patcher

static BOOL M420IsAdURL(NSURL *url) {
    if (!url || !M420Bool(k420NoAds, YES)) return NO;
    NSString *abs = url.absoluteString.lowercaseString;
    if (!abs) return NO;
    return ([abs containsString:@"/ad-logic/"] ||
            [abs containsString:@"/ads/v"] ||
            [abs containsString:@"/ad-event"] ||
            [abs containsString:@"/sponsored"] ||
            [abs containsString:@"ads-fa.spotify.com"] ||
            [abs containsString:@"adeventtracker.spotify.com"] ||
            [abs containsString:@"audio-ak-spotify-com.akamaized.net/ad"] ||
            [abs containsString:@"video-ak-spotify-com.akamaized.net/ad"] ||
            [abs containsString:@"doubleclick.net"] ||
            [abs containsString:@"googlesyndication.com"] ||
            [abs containsString:@"moatads.com"] ||
            [abs containsString:@"pubads.g.doubleclick"]);
}

static BOOL M420IsBootstrapOrUcsURL(NSURL *url) {
    if (!url) return NO;
    NSString *abs = url.absoluteString.lowercaseString;
    if (!abs) return NO;
    return ([abs containsString:@"/bootstrap/v1/bootstrap"] ||
            [abs containsString:@"/user-customization-service/v1/customize"]);
}

static void M420PatchProtoFlag(NSMutableData *data, const char *key, BOOL targetVal) {
    if (!data || data.length < 10) return;
    size_t keyLen = strlen(key);
    if (keyLen == 0 || keyLen > 120) return;
    uint8_t *bytes = (uint8_t *)data.mutableBytes;
    NSUInteger len = data.length;
    if (len < keyLen + 7) return;

    for (NSUInteger i = 0; i <= len - (keyLen + 7); i++) {
        if (bytes[i] == 0x0A && bytes[i + 1] == (uint8_t)keyLen &&
            memcmp(bytes + i + 2, key, keyLen) == 0) {
            NSUInteger pos = i + 2 + keyLen;
            if (pos + 4 < len && bytes[pos] == 0x12) {
                uint8_t subLen = bytes[pos + 1];
                if (subLen == 0x02 && pos + 3 < len && bytes[pos + 2] == 0x10) {
                    bytes[pos + 3] = targetVal ? 0x01 : 0x00;
                } else if (subLen == 0x03 && pos + 4 < len &&
                           bytes[pos + 2] == 0x22 && bytes[pos + 3] == 0x01 &&
                           (bytes[pos + 4] == '0' || bytes[pos + 4] == '1')) {
                    bytes[pos + 4] = targetVal ? '1' : '0';
                }
            }
        }
    }
}

static void M420PatchAllProtoFlags(NSMutableData *data) {
    gM420PatchedPacketsCount += 1;
    if (M420Bool(k420NoAds, YES)) {
        M420PatchProtoFlag(data, "ads", NO);
        M420PatchProtoFlag(data, "ad-formats-preroll-video", NO);
        M420PatchProtoFlag(data, "ad-formats-audio", NO);
        M420PatchProtoFlag(data, "nft-disabled", YES);
    }
    if (M420Bool(k420OnDemand, YES)) {
        M420PatchProtoFlag(data, "on-demand", YES);
        M420PatchProtoFlag(data, "unrestricted", YES);
        M420PatchProtoFlag(data, "shuffle", NO);
        M420PatchProtoFlag(data, "shuffle-restricted", NO);
        M420PatchProtoFlag(data, "pick-and-shuffle", NO);
        M420PatchProtoFlag(data, "disable-blocked-track-cap", YES);
        M420PatchProtoFlag(data, "high-bitrate", YES);
        M420PatchProtoFlag(data, "mobile-login", YES);
    }
}

static NSMutableSet *M420SwizzledMethods(void) {
    static NSMutableSet *set = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ set = [NSMutableSet set]; });
    return set;
}

static void M420HookSessionDelegateClass(Class cls) {
    if (!cls) return;
    @synchronized(M420SwizzledMethods()) {
        SEL sel = @selector(URLSession:dataTask:didReceiveData:);
        Method m = class_getInstanceMethod(cls, sel);
        if (!m) return;
        NSValue *key = [NSValue valueWithPointer:m];
        if ([M420SwizzledMethods() containsObject:key]) return;
        [M420SwizzledMethods() addObject:key];

        IMP origIMP = method_getImplementation(m);
        typedef void (*OrigFunc)(id, SEL, NSURLSession *, NSURLSessionDataTask *, NSData *);
        OrigFunc origFn = (OrigFunc)origIMP;

        id block = ^(id selfObj, NSURLSession *session, NSURLSessionDataTask *dataTask, NSData *data) {
            NSURL *url = dataTask.originalRequest.URL ?: dataTask.currentRequest.URL;
            if (M420IsAdURL(url)) {
                gM420BlockedAdsCount += 1;
                [dataTask cancel];
                return;
            }
            NSData *outData = data;
            if (M420IsBootstrapOrUcsURL(url) && data.length > 0) {
                NSMutableData *patched = [data mutableCopy];
                M420PatchAllProtoFlags(patched);
                outData = patched;
            }
            origFn(selfObj, sel, session, dataTask, outData);
        };
        method_setImplementation(m, imp_implementationWithBlock(block));
    }
}

%hook NSURLSession

+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration
                                  delegate:(id<NSURLSessionDelegate>)delegate
                             delegateQueue:(NSOperationQueue *)queue {
    if (delegate) M420HookSessionDelegateClass([delegate class]);
    return %orig;
}

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request
                            completionHandler:(void (^)(NSData *data, NSURLResponse *response, NSError *error))completionHandler {
    if (M420IsAdURL(request.URL)) {
        gM420BlockedAdsCount += 1;
        NSURLRequest *blocked = [NSURLRequest requestWithURL:[NSURL URLWithString:@"https://127.0.0.1/blocked"]];
        NSURLSessionDataTask *task = %orig(blocked, completionHandler);
        [task cancel];
        return task;
    }
    if (M420IsBootstrapOrUcsURL(request.URL) && completionHandler) {
        void (^wrapped)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
            NSData *outData = data;
            if (data.length > 0 && !error) {
                NSMutableData *patched = [data mutableCopy];
                M420PatchAllProtoFlags(patched);
                outData = patched;
            }
            completionHandler(outData, response, error);
        };
        return %orig(request, wrapped);
    }
    return %orig;
}

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request {
    if (M420IsAdURL(request.URL)) {
        gM420BlockedAdsCount += 1;
        NSURLRequest *blocked = [NSURLRequest requestWithURL:[NSURL URLWithString:@"https://127.0.0.1/blocked"]];
        NSURLSessionDataTask *task = %orig(blocked);
        [task cancel];
        return task;
    }
    return %orig;
}

%end

static NSString *M420OverrideProductState(NSString *key) {
    if (![key isKindOfClass:[NSString class]]) return nil;
    if (M420Bool(k420NoAds, YES)) {
        if ([key isEqualToString:@"ads"] ||
            [key isEqualToString:@"ad-formats-preroll-video"] ||
            [key isEqualToString:@"ad-formats-audio"]) return @"0";
    }
    if (M420Bool(k420OnDemand, YES)) {
        if ([key isEqualToString:@"type"] || [key isEqualToString:@"catalogue"]) return @"premium";
        if ([key isEqualToString:@"on-demand"] || [key isEqualToString:@"disable-blocked-track-cap"]) return @"1";
        if ([key isEqualToString:@"shuffle"] ||
            [key isEqualToString:@"shuffle-restricted"] ||
            [key isEqualToString:@"pick-and-shuffle"]) return @"0";
        if ([key isEqualToString:@"streaming-rules"]) return @"";
    }
    return nil;
}

%hook SPTProductState
- (NSString *)stringForKey:(NSString *)key { return M420OverrideProductState(key) ?: %orig; }
- (id)objectForKeyedSubscript:(id)key { return M420OverrideProductState(key) ?: %orig; }
%end

%hook SPTCoreProductState
- (NSString *)stringForKey:(NSString *)key { return M420OverrideProductState(key) ?: %orig; }
%end

%hook SPTPlayerRestrictions
- (NSSet *)disallowSkippingNextReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowSkippingPrevReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowSeekingReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowPeekingNextReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowPeekingPrevReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowTogglingRepeatContextReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowTogglingRepeatTrackReasons { return M420Bool(k420UnlimitedSkips, YES) ? [NSSet set] : %orig; }
- (NSSet *)disallowTogglingShuffleReasons { return M420Bool(k420OnDemand, YES) ? [NSSet set] : %orig; }
%end

%hook SPTAdsManager
- (BOOL)isAdPlaying { return M420Bool(k420NoAds, YES) ? NO : %orig; }
%end

#pragma mark - Global UI Hooks (Liquid Glass, OLED, Themes, Shake)

%hook UIWindow

- (void)didMoveToSuperview {
    %orig;
    if (M420Bool(k420Enabled, YES)) self.tintColor = M420AccentColor();
}

- (void)makeKeyAndVisible {
    %orig;
    if (M420Bool(k420Enabled, YES)) self.tintColor = M420AccentColor();
    [[Mod420Presenter shared] syncFloatingButton];
}

- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    %orig;
    if (motion == UIEventSubtypeMotionShake && M420Bool(k420ShakeMenu, YES)) {
        M420FireImpactHaptic();
        [[Mod420Presenter shared] openSettings];
    }
}

%end

%hook UITabBar

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(k420Enabled, YES)) return;

    self.tintColor = M420AccentColor();
    self.unselectedItemTintColor = [UIColor colorWithWhite:0.68 alpha:1.0];
    if (M420Bool(k420FloatingTabBar, YES)) {
        self.translucent = YES;
        self.backgroundImage = [UIImage new];
        self.shadowImage = [UIImage new];
        self.backgroundColor = [UIColor clearColor];
        for (UIView *sub in self.subviews) {
            if ([NSStringFromClass([sub class]) containsString:@"BarBackground"]) {
                sub.alpha = 0.0;
            }
        }
    }
    Mod420GlassDockController *dock = M420AttachDockIfNeeded(self);
    [dock layout];
}

- (void)setSelectedItem:(UITabBarItem *)selectedItem {
    %orig;
    Mod420GlassDockController *dock = objc_getAssociatedObject(self, kM420DockAssocKey);
    if (dock && selectedItem) {
        NSUInteger idx = [self.items indexOfObject:selectedItem];
        if (idx != NSNotFound) {
            [dock moveLensToIndex:(NSInteger)idx animated:YES];
        }
    }
}

%end

%hook UIView

- (void)setBackgroundColor:(UIColor *)backgroundColor {
    if (M420Bool(k420Enabled, YES) && backgroundColor && self.tag < 42000) {
        if (M420Bool(k420RecolorGreen, YES) && M420IsSpotifyGreen(backgroundColor)) {
            %orig(M420AccentColor());
            return;
        }
    }
    %orig;
}

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(k420Enabled, YES) || self.tag >= 42000) return;

    NSInteger role = M420ClassRole([self class]);
    if (role == 1 && self.bounds.size.width > 260.0 && self.bounds.size.height >= 48.0 && self.bounds.size.height <= 120.0) {
        if (M420Bool(k420FloatingTabBar, YES)) {
            self.backgroundColor = [UIColor clearColor];
            Mod420GlassDockController *dock = M420AttachDockIfNeeded(self);
            [dock layout];
        }
    } else if (role == 2) {
        M420StyleCapsuleMiniPlayer(self);
    }
}

- (void)didMoveToWindow {
    %orig;
    if (!self.window || !M420Bool(k420Enabled, YES) || self.tag >= 42000) return;
    if (M420Bool(k420OLEDBlack, NO) && M420IsSpotifyDarkGray(self.backgroundColor)) {
        BOOL large = (self.bounds.size.width > 280.0 && self.bounds.size.height > 120.0);
        if (large || [self isKindOfClass:[UITableView class]] || [self isKindOfClass:[UICollectionView class]]) {
            self.backgroundColor = [UIColor blackColor];
        }
    }
}

%end

%hook UIButton

- (void)setTintColor:(UIColor *)tintColor {
    if (M420Bool(k420Enabled, YES) && M420Bool(k420RecolorGreen, YES) && M420IsSpotifyGreen(tintColor)) {
        %orig(M420AccentColor());
        return;
    }
    %orig;
}

- (void)sendAction:(SEL)action to:(id)target forEvent:(UIEvent *)event {
    M420FireImpactHaptic();
    %orig;
}

%end

%hook UINavigationBar

- (void)layoutSubviews {
    %orig;
    if (M420Bool(k420Enabled, YES)) {
        self.tintColor = M420AccentColor();
        self.translucent = YES;
    }
}

%end

%hook UISlider

- (void)didMoveToWindow {
    %orig;
    if (M420Bool(k420Enabled, YES)) {
        self.minimumTrackTintColor = M420AccentColor();
    }
}

%end

%hook UIImageView

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(k420Enabled, YES)) return;

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    if (w >= 44.0 && w <= 390.0 && fabs(w - h) < 2.0) {
        if (self.layer.cornerRadius != w / 2.0) {
            NSInteger mode = M420Int(k420CoverRadiusMode, 0);
            CGFloat r = (w > 180.0) ? 14.0 : 9.0;
            if (mode == 1) r = (w > 180.0) ? 20.0 : 12.0;
            else if (mode == 2) r = 4.0;
            self.layer.cornerRadius = r;
            self.layer.cornerCurve = kCACornerCurveContinuous;
            self.clipsToBounds = YES;
        }
    }
}

%end
