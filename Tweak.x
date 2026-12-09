#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>

static NSString *const kM420AppleUI        = @"420mode_apple_ui";
static NSString *const kM420NoAds          = @"420mode_no_ads";
static NSString *const kM420UnlimitedSkips = @"420mode_unlimited_skips";
static NSString *const kM420OnDemand       = @"420mode_on_demand";

static BOOL M420Bool(NSString *key, BOOL defaultValue) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults objectForKey:key] == nil) {
        return defaultValue;
    }
    return [defaults boolForKey:key];
}

static void M420SetBool(NSString *key, BOOL value) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:value forKey:key];
    [defaults synchronize];
}

static UIColor *AppleMusicRed(void) {
    return [UIColor colorWithRed:0.980 green:0.176 blue:0.282 alpha:1.0]; // #FA2D48
}

#pragma mark - 420mode Settings View Controller

@interface Mode420SettingsViewController : UITableViewController
@end

@implementation Mode420SettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"420mode";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = AppleMusicRed();
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                             target:self
                             action:@selector(closeSettings)];
}

- (void)closeSettings {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 1;
    if (section == 1) return 3;
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Интерфейс (Apple Music)";
    if (section == 1) return @"Воспроизведение и реклама";
    return @"Применение изменений";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 1) {
        return @"После изменения настроек воспроизведения перезапустите Spotify.";
    }
    if (section == 2) {
        return @"420mode v2.0 — Liquid Glass UI & Playback Mod";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"M420Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
    }

    cell.textLabel.textColor = [UIColor labelColor];
    cell.textLabel.textAlignment = NSTextAlignmentNatural;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    cell.detailTextLabel.text = nil;
    cell.accessoryView = nil;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    if (indexPath.section == 2) {
        cell.textLabel.text = @"Перезапустить Spotify";
        cell.textLabel.textColor = AppleMusicRed();
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
        return cell;
    }

    UISwitch *toggle = [[UISwitch alloc] init];
    toggle.onTintColor = AppleMusicRed();
    [toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];

    if (indexPath.section == 0 && indexPath.row == 0) {
        cell.textLabel.text = @"Apple Music UI (Liquid Glass)";
        cell.detailTextLabel.text = @"Размытие панелей, акцент #FA2D48, скругление обложек";
        toggle.tag = 100;
        toggle.on = M420Bool(kM420AppleUI, YES);
    } else if (indexPath.section == 1 && indexPath.row == 0) {
        cell.textLabel.text = @"Без рекламы (No Ads)";
        cell.detailTextLabel.text = @"Блокировка рекламных вставок и баннеров";
        toggle.tag = 101;
        toggle.on = M420Bool(kM420NoAds, YES);
    } else if (indexPath.section == 1 && indexPath.row == 1) {
        cell.textLabel.text = @"Бесконечные скипы и перемотка";
        cell.detailTextLabel.text = @"Снятие лимитов на пропуск и перемотку треков";
        toggle.tag = 102;
        toggle.on = M420Bool(kM420UnlimitedSkips, YES);
    } else if (indexPath.section == 1 && indexPath.row == 2) {
        cell.textLabel.text = @"Свободный выбор треков (On-Demand)";
        cell.detailTextLabel.text = @"Отключение принудительного перемешивания";
        toggle.tag = 103;
        toggle.on = M420Bool(kM420OnDemand, YES);
    }

    cell.accessoryView = toggle;
    return cell;
}

- (void)switchChanged:(UISwitch *)sender {
    if (sender.tag == 100) M420SetBool(kM420AppleUI, sender.isOn);
    else if (sender.tag == 101) M420SetBool(kM420NoAds, sender.isOn);
    else if (sender.tag == 102) M420SetBool(kM420UnlimitedSkips, sender.isOn);
    else if (sender.tag == 103) M420SetBool(kM420OnDemand, sender.isOn);
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 2 && indexPath.row == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Перезапустить Spotify?"
                                                                       message:@"Приложение закроется. Откройте его заново для применения настроек."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Закрыть" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            exit(0);
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end

#pragma mark - Settings Presenter & Injection into Spotify Settings

@interface Mode420Presenter : NSObject
+ (instancetype)shared;
- (void)openSettings;
@end

@implementation Mode420Presenter

+ (instancetype)shared {
    static Mode420Presenter *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[Mode420Presenter alloc] init];
    });
    return instance;
}

- (UIViewController *)topViewController {
    UIWindow *keyWindow = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    keyWindow = window;
                    break;
                }
            }
        }
    }
    UIViewController *vc = keyWindow.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    return vc;
}

- (void)openSettings {
    UIViewController *top = [self topViewController];
    if (!top) return;
    if ([top isKindOfClass:[UINavigationController class]]) {
        UIViewController *root = ((UINavigationController *)top).viewControllers.firstObject;
        if ([root isKindOfClass:[Mode420SettingsViewController class]]) return;
    }

    Mode420SettingsViewController *settingsVC = [[Mode420SettingsViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [top presentViewController:nav animated:YES completion:nil];
}

@end

static BOOL M420IsSpotifySettingsVC(UIViewController *vc) {
    if (!vc || [vc isKindOfClass:[Mode420SettingsViewController class]]) return NO;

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

static UIView *M420BuildSettingsBanner(CGFloat width) {
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 78.0)];
    container.tag = 42098;
    container.backgroundColor = [UIColor clearColor];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16.0, 10.0, width - 32.0, 58.0)];
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.backgroundColor = [UIColor colorWithWhite:0.14 alpha:0.92];
    card.layer.cornerRadius = 14.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 0.75;
    card.layer.borderColor = [AppleMusicRed() colorWithAlphaComponent:0.55].CGColor;

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0, 10.0, width - 80.0, 20.0)];
    titleLabel.text = @"420mode — Настройки мода";
    titleLabel.font = [UIFont systemFontOfSize:16.0 weight:UIFontWeightSemibold];
    titleLabel.textColor = AppleMusicRed();
    titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *subLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0, 31.0, width - 80.0, 16.0)];
    subLabel.text = @"Apple Music UI, антиреклама и скипы";
    subLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular];
    subLabel.textColor = [UIColor colorWithWhite:0.72 alpha:1.0];
    subLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *chevron = [[UILabel alloc] initWithFrame:CGRectMake(width - 56.0, 16.0, 16.0, 26.0)];
    chevron.text = @"›";
    chevron.font = [UIFont systemFontOfSize:24.0 weight:UIFontWeightLight];
    chevron.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    chevron.textAlignment = NSTextAlignmentRight;
    chevron.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;

    [card addSubview:titleLabel];
    [card addSubview:subLabel];
    [card addSubview:chevron];
    [container addSubview:card];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
        initWithTarget:[Mode420Presenter shared]
                action:@selector(openSettings)];
    [card addGestureRecognizer:tap];
    card.userInteractionEnabled = YES;

    return container;
}

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (!M420IsSpotifySettingsVC(self)) return;

    if (self.navigationItem.rightBarButtonItem.tag != 42099) {
        UIBarButtonItem *btn = [[UIBarButtonItem alloc]
            initWithTitle:@"420mode"
                    style:UIBarButtonItemStylePlain
                   target:[Mode420Presenter shared]
                   action:@selector(openSettings)];
        btn.tag = 42099;
        btn.tintColor = AppleMusicRed();
        self.navigationItem.rightBarButtonItem = btn;
    }

    UITableView *tableView = M420FindTableView(self.view, 0);
    if (tableView && !tableView.tableHeaderView) {
        CGFloat w = tableView.bounds.size.width > 0 ? tableView.bounds.size.width : UIScreen.mainScreen.bounds.size.width;
        tableView.tableHeaderView = M420BuildSettingsBanner(w);
    }
}

%end

#pragma mark - Ad Blocking & Playback Unlock Hooks

static BOOL M420IsAdURL(NSURL *url) {
    if (!url || !M420Bool(kM420NoAds, YES)) return NO;
    NSString *abs = url.absoluteString.lowercaseString;
    if (!abs) return NO;
    return ([abs containsString:@"/ad-logic/"] ||
            [abs containsString:@"/ads/v"] ||
            [abs containsString:@"ads-fa.spotify.com"] ||
            [abs containsString:@"adeventtracker.spotify.com"] ||
            [abs containsString:@"doubleclick.net"] ||
            [abs containsString:@"googlesyndication.com"]);
}

%hook NSURLSession

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request
                            completionHandler:(void (^)(NSData *data, NSURLResponse *response, NSError *error))completionHandler {
    if (M420IsAdURL(request.URL)) {
        NSURLRequest *blocked = [NSURLRequest requestWithURL:[NSURL URLWithString:@"https://127.0.0.1/blocked"]];
        NSURLSessionDataTask *task = %orig(blocked, completionHandler);
        [task cancel];
        return task;
    }
    return %orig;
}

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request {
    if (M420IsAdURL(request.URL)) {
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

    if (M420Bool(kM420NoAds, YES)) {
        if ([key isEqualToString:@"ads"] ||
            [key isEqualToString:@"ad-formats-preroll-video"] ||
            [key isEqualToString:@"ad-formats-audio"]) {
            return @"0";
        }
    }

    if (M420Bool(kM420OnDemand, YES)) {
        if ([key isEqualToString:@"type"] || [key isEqualToString:@"catalogue"]) return @"premium";
        if ([key isEqualToString:@"on-demand"] || [key isEqualToString:@"disable-blocked-track-cap"]) return @"1";
        if ([key isEqualToString:@"shuffle"] ||
            [key isEqualToString:@"shuffle-restricted"] ||
            [key isEqualToString:@"pick-and-shuffle"]) {
            return @"0";
        }
        if ([key isEqualToString:@"streaming-rules"]) return @"";
    }

    return nil;
}

%hook SPTProductState

- (NSString *)stringForKey:(NSString *)key {
    NSString *overrideVal = M420OverrideProductState(key);
    return overrideVal ?: %orig;
}

- (id)objectForKeyedSubscript:(id)key {
    NSString *overrideVal = M420OverrideProductState(key);
    return overrideVal ?: %orig;
}

%end

%hook SPTCoreProductState

- (NSString *)stringForKey:(NSString *)key {
    NSString *overrideVal = M420OverrideProductState(key);
    return overrideVal ?: %orig;
}

%end

%hook SPTPlayerRestrictions

- (NSSet *)disallowSkippingNextReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowSkippingPrevReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowSeekingReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowPeekingNextReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowPeekingPrevReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowTogglingRepeatContextReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowTogglingRepeatTrackReasons {
    return M420Bool(kM420UnlimitedSkips, YES) ? [NSSet set] : %orig;
}

- (NSSet *)disallowTogglingShuffleReasons {
    return M420Bool(kM420OnDemand, YES) ? [NSSet set] : %orig;
}

%end

%hook SPTAdsManager

- (BOOL)isAdPlaying {
    return M420Bool(kM420NoAds, YES) ? NO : %orig;
}

%end

#pragma mark - Apple Music UI (Liquid Glass)

%hook UIWindow

- (void)didMoveToSuperview {
    %orig;
    if (M420Bool(kM420AppleUI, YES)) {
        self.tintColor = AppleMusicRed();
    }
}

- (void)makeKeyAndVisible {
    %orig;
    if (M420Bool(kM420AppleUI, YES)) {
        self.tintColor = AppleMusicRed();
    }
}

%end

%hook UITabBar

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(kM420AppleUI, YES)) return;

    self.tintColor = AppleMusicRed();
    self.unselectedItemTintColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.translucent = YES;
    self.backgroundImage = [UIImage new];
    self.shadowImage = [UIImage new];
    self.backgroundColor = [UIColor clearColor];

    if (![self viewWithTag:42001]) {
        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark];
        UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
        blurView.frame = self.bounds;
        blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        blurView.tag = 42001;
        blurView.userInteractionEnabled = NO;
        [self insertSubview:blurView atIndex:0];
    } else {
        [self viewWithTag:42001].frame = self.bounds;
    }
}

%end

%hook UINavigationBar

- (void)layoutSubviews {
    %orig;
    if (M420Bool(kM420AppleUI, YES)) {
        self.tintColor = AppleMusicRed();
        self.translucent = YES;
    }
}

%end

%hook UISlider

- (void)didMoveToWindow {
    %orig;
    if (M420Bool(kM420AppleUI, YES)) {
        self.minimumTrackTintColor = AppleMusicRed();
    }
}

%end

%hook UIImageView

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(kM420AppleUI, YES)) return;

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    if (w >= 44.0 && w <= 380.0 && fabs(w - h) < 2.0) {
        if (self.layer.cornerRadius < 6.0 && self.layer.cornerRadius != w / 2.0) {
            self.layer.cornerRadius = (w > 180.0) ? 14.0 : 8.0;
            self.layer.cornerCurve = kCACornerCurveContinuous;
            self.clipsToBounds = YES;
        }
    }
}

%end
