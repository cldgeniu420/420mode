#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>

#pragma mark - Settings Keys & Helpers

static NSString *const k420AppleUI         = @"m420_apple_ui";
static NSString *const k420AccentIndex     = @"m420_accent_index";
static NSString *const k420RecolorGreen    = @"m420_recolor_green";
static NSString *const k420OLEDBlack       = @"m420_oled_black";
static NSString *const k420NoAds           = @"m420_no_ads";
static NSString *const k420UnlimitedSkips  = @"m420_unlimited_skips";
static NSString *const k420OnDemand        = @"m420_on_demand";
static NSString *const k420HideUpsells     = @"m420_hide_upsells";
static NSString *const k420Haptics         = @"m420_haptics";
static NSString *const k420KeepAwake       = @"m420_keep_awake";
static NSString *const k420ShakeMenu       = @"m420_shake_menu";

static BOOL M420Bool(NSString *key, BOOL defaultValue) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults objectForKey:key] == nil) return defaultValue;
    return [defaults boolForKey:key];
}

static void M420SetBool(NSString *key, BOOL value) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:value forKey:key];
    [defaults synchronize];
}

static NSInteger M420Int(NSString *key, NSInteger defaultValue) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([defaults objectForKey:key] == nil) return defaultValue;
    return [defaults integerForKey:key];
}

static void M420SetInt(NSString *key, NSInteger value) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:value forKey:key];
    [defaults synchronize];
}

static NSArray<NSString *> *M420ThemeNames(void) {
    return @[
        @"Apple Music Red",
        @"420 Emerald",
        @"Purple Haze",
        @"Ocean Blue",
        @"Sunset Gold"
    ];
}

static UIColor *M420AccentColor(void) {
    NSInteger idx = M420Int(k420AccentIndex, 0);
    switch (idx) {
        case 1:  return [UIColor colorWithRed:0.000 green:0.902 blue:0.463 alpha:1.0]; // #00E676
        case 2:  return [UIColor colorWithRed:0.749 green:0.353 blue:0.949 alpha:1.0]; // #BF5AF2
        case 3:  return [UIColor colorWithRed:0.039 green:0.518 blue:1.000 alpha:1.0]; // #0A84FF
        case 4:  return [UIColor colorWithRed:1.000 green:0.839 blue:0.039 alpha:1.0]; // #FFD60A
        default: return [UIColor colorWithRed:0.980 green:0.176 blue:0.282 alpha:1.0]; // #FA2D48
    }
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

static void M420ApplyKeepAwake(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication sharedApplication].idleTimerDisabled = M420Bool(k420KeepAwake, NO);
    });
}

#pragma mark - 420 Settings View Controller

@interface Mod420SettingsViewController : UITableViewController
@end

@implementation Mod420SettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"420";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.view.tintColor = M420AccentColor();
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                             target:self
                             action:@selector(closeSettings)];
}

- (void)closeSettings {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 4; // UI & Themes
    if (section == 1) return 4; // Playback & Anti-Ads
    if (section == 2) return 3; // Tools
    return 2;                   // Actions
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Дизайн и темы";
    if (section == 1) return @"Антиреклама и воспроизведение";
    if (section == 2) return @"Дополнительные функции";
    return @"Управление";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 1) {
        return @"После изменения параметров рекламы и воспроизведения перезапустите Spotify.";
    }
    if (section == 3) {
        return @"420 Mod v3.0 • Встряхните iPhone в любом месте Spotify, чтобы открыть это меню.";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"M420SettingsCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
    }

    UIColor *accent = M420AccentColor();
    cell.textLabel.textColor = [UIColor labelColor];
    cell.textLabel.textAlignment = NSTextAlignmentNatural;
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
    cell.detailTextLabel.text = nil;
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    // Theme picker row
    if (indexPath.section == 0 && indexPath.row == 0) {
        NSArray<NSString *> *themes = M420ThemeNames();
        NSInteger idx = M420Int(k420AccentIndex, 0);
        if (idx < 0 || idx >= (NSInteger)themes.count) idx = 0;
        cell.textLabel.text = @"Акцентный цвет";
        cell.detailTextLabel.text = themes[idx];
        cell.detailTextLabel.textColor = accent;
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
        return cell;
    }

    // Action rows
    if (indexPath.section == 3) {
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Очистить кэш Spotify";
            cell.textLabel.textColor = [UIColor systemOrangeColor];
        } else {
            cell.textLabel.text = @"Перезапустить Spotify";
            cell.textLabel.textColor = accent;
        }
        return cell;
    }

    // Switch rows
    UISwitch *toggle = [[UISwitch alloc] init];
    toggle.onTintColor = accent;
    [toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];

    if (indexPath.section == 0) {
        if (indexPath.row == 1) {
            cell.textLabel.text = @"Liquid Glass UI";
            cell.detailTextLabel.text = @"Размытие нижней панели и скругление обложек";
            toggle.tag = 101;
            toggle.on = M420Bool(k420AppleUI, YES);
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Перекраска зелёных кнопок";
            cell.detailTextLabel.text = @"Заменяет зелёный цвет Spotify на выбранную тему";
            toggle.tag = 102;
            toggle.on = M420Bool(k420RecolorGreen, YES);
        } else if (indexPath.row == 3) {
            cell.textLabel.text = @"OLED True Black";
            cell.detailTextLabel.text = @"Чисто чёрный фон #000000 вместо серого";
            toggle.tag = 103;
            toggle.on = M420Bool(k420OLEDBlack, NO);
        }
    } else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Антиреклама (No Ads)";
            cell.detailTextLabel.text = @"Блокировка рекламных доменов и флагов ads";
            toggle.tag = 201;
            toggle.on = M420Bool(k420NoAds, YES);
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Бесконечные скипы и перемотка";
            cell.detailTextLabel.text = @"Снятие ограничений на пропуск треков";
            toggle.tag = 202;
            toggle.on = M420Bool(k420UnlimitedSkips, YES);
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Свободный выбор треков (On-Demand)";
            cell.detailTextLabel.text = @"Патч Protobuf-флагов on-demand и shuffle";
            toggle.tag = 203;
            toggle.on = M420Bool(k420OnDemand, YES);
        } else if (indexPath.row == 3) {
            cell.textLabel.text = @"Скрывать окна «Получить Premium»";
            cell.detailTextLabel.text = @"Автоматически закрывает баннеры подписки";
            toggle.tag = 204;
            toggle.on = M420Bool(k420HideUpsells, YES);
        }
    } else if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Тактильный отклик (Haptics)";
            cell.detailTextLabel.text = @"Лёгкая вибрация при нажатиях в плеере";
            toggle.tag = 301;
            toggle.on = M420Bool(k420Haptics, YES);
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Не гасить экран";
            cell.detailTextLabel.text = @"Удобно в машине и при чтении текстов";
            toggle.tag = 302;
            toggle.on = M420Bool(k420KeepAwake, NO);
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Открывать «420» встряхиванием";
            cell.detailTextLabel.text = @"Встряхните iPhone для быстрого доступа";
            toggle.tag = 303;
            toggle.on = M420Bool(k420ShakeMenu, YES);
        }
    }

    cell.accessoryView = toggle;
    return cell;
}

- (void)switchChanged:(UISwitch *)sender {
    switch (sender.tag) {
        case 101: M420SetBool(k420AppleUI, sender.isOn); break;
        case 102: M420SetBool(k420RecolorGreen, sender.isOn); break;
        case 103: M420SetBool(k420OLEDBlack, sender.isOn); break;
        case 201: M420SetBool(k420NoAds, sender.isOn); break;
        case 202: M420SetBool(k420UnlimitedSkips, sender.isOn); break;
        case 203: M420SetBool(k420OnDemand, sender.isOn); break;
        case 204: M420SetBool(k420HideUpsells, sender.isOn); break;
        case 301: M420SetBool(k420Haptics, sender.isOn); break;
        case 302: M420SetBool(k420KeepAwake, sender.isOn); M420ApplyKeepAwake(); break;
        case 303: M420SetBool(k420ShakeMenu, sender.isOn); break;
        default: break;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == 0 && indexPath.row == 0) {
        UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Акцентный цвет 420"
                                                                       message:@"Выберите цветовую тему интерфейса"
                                                                preferredStyle:UIAlertControllerStyleActionSheet];
        NSArray<NSString *> *themes = M420ThemeNames();
        for (NSInteger i = 0; i < (NSInteger)themes.count; i++) {
            [sheet addAction:[UIAlertAction actionWithTitle:themes[i]
                                                      style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction *action) {
                M420SetInt(k420AccentIndex, i);
                self.view.tintColor = M420AccentColor();
                [self.tableView reloadData];
            }]];
        }
        [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
        if (sheet.popoverPresentationController) {
            sheet.popoverPresentationController.sourceView = self.view;
            sheet.popoverPresentationController.sourceRect = CGRectMake(self.view.bounds.size.width / 2.0, self.view.bounds.size.height / 2.0, 1, 1);
        }
        [self presentViewController:sheet animated:YES completion:nil];
        return;
    }

    if (indexPath.section == 3 && indexPath.row == 0) {
        NSString *cacheDir = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
        NSFileManager *fm = [NSFileManager defaultManager];
        NSArray<NSString *> *items = [fm contentsOfDirectoryAtPath:cacheDir error:nil];
        for (NSString *item in items) {
            [fm removeItemAtPath:[cacheDir stringByAppendingPathComponent:item] error:nil];
        }
        UIAlertController *done = [UIAlertController alertControllerWithTitle:@"Кэш очищен"
                                                                      message:@"Временные файлы Spotify удалены. Перезапустите приложение."
                                                               preferredStyle:UIAlertControllerStyleAlert];
        [done addAction:[UIAlertAction actionWithTitle:@"ОК" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:done animated:YES completion:nil];
        return;
    }

    if (indexPath.section == 3 && indexPath.row == 1) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Перезапустить Spotify?"
                                                                       message:@"Приложение закроется. Откройте его снова для применения всех настроек 420."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Закрыть" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
            exit(0);
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end

#pragma mark - Presenter & Spotify Settings Injection

@interface Mod420Presenter : NSObject
+ (instancetype)shared;
- (void)openSettings;
@end

@implementation Mod420Presenter

+ (instancetype)shared {
    static Mod420Presenter *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[Mod420Presenter alloc] init];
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
        if ([root isKindOfClass:[Mod420SettingsViewController class]]) return;
    }

    Mod420SettingsViewController *settingsVC = [[Mod420SettingsViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [top presentViewController:nav animated:YES completion:nil];
}

@end

static BOOL M420IsSpotifySettingsVC(UIViewController *vc) {
    if (!vc || [vc isKindOfClass:[Mod420SettingsViewController class]]) return NO;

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

static BOOL M420ViewContainsUpsellText(UIView *view, NSInteger depth) {
    if (!view || depth > 6) return NO;

    NSString *text = nil;
    if ([view isKindOfClass:[UILabel class]]) {
        text = ((UILabel *)view).text.lowercaseString;
    } else if ([view isKindOfClass:[UIButton class]]) {
        text = ((UIButton *)view).currentTitle.lowercaseString;
    }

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
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 78.0)];
    container.tag = 42098;
    container.backgroundColor = [UIColor clearColor];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16.0, 10.0, width - 32.0, 58.0)];
    card.tag = 42097;
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.backgroundColor = [UIColor colorWithWhite:0.14 alpha:0.94];
    card.layer.cornerRadius = 14.0;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 0.85;
    card.layer.borderColor = [accent colorWithAlphaComponent:0.65].CGColor;

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0, 10.0, width - 80.0, 20.0)];
    titleLabel.text = @"420 — Настройки мода";
    titleLabel.font = [UIFont systemFontOfSize:16.0 weight:UIFontWeightBold];
    titleLabel.textColor = accent;
    titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *subLabel = [[UILabel alloc] initWithFrame:CGRectMake(16.0, 31.0, width - 80.0, 16.0)];
    subLabel.text = @"Темы, OLED, антиреклама, скипы и утилиты";
    subLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular];
    subLabel.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    subLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *chevron = [[UILabel alloc] initWithFrame:CGRectMake(width - 56.0, 16.0, 16.0, 26.0)];
    chevron.text = @"›";
    chevron.font = [UIFont systemFontOfSize:24.0 weight:UIFontWeightLight];
    chevron.textColor = [UIColor colorWithWhite:0.60 alpha:1.0];
    chevron.textAlignment = NSTextAlignmentRight;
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

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    M420ApplyKeepAwake();

    if ([self isKindOfClass:[Mod420SettingsViewController class]]) return;

    // Auto-dismiss Premium upsell sheets
    if (M420Bool(k420HideUpsells, YES) && self.presentingViewController != nil) {
        BOOL isOurSettings = NO;
        if ([self isKindOfClass:[UINavigationController class]]) {
            UIViewController *root = ((UINavigationController *)self).viewControllers.firstObject;
            if ([root isKindOfClass:[Mod420SettingsViewController class]]) isOurSettings = YES;
        }
        if (!isOurSettings && M420ViewContainsUpsellText(self.view, 0)) {
            [self dismissViewControllerAnimated:NO completion:nil];
            return;
        }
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

    UITableView *tableView = M420FindTableView(self.view, 0);
    if (tableView && !tableView.tableHeaderView) {
        CGFloat w = tableView.bounds.size.width > 0 ? tableView.bounds.size.width : UIScreen.mainScreen.bounds.size.width;
        tableView.tableHeaderView = M420BuildSettingsBanner(w);
    }
}

%end

#pragma mark - Anti-Ads & Binary Protobuf Patcher (bootstrap / customize)

static BOOL M420IsAdURL(NSURL *url) {
    if (!url || !M420Bool(k420NoAds, YES)) return NO;
    NSString *abs = url.absoluteString.lowercaseString;
    if (!abs) return NO;
    return ([abs containsString:@"/ad-logic/"] ||
            [abs containsString:@"/ads/v"] ||
            [abs containsString:@"/ad-event"] ||
            [abs containsString:@"ads-fa.spotify.com"] ||
            [abs containsString:@"adeventtracker.spotify.com"] ||
            [abs containsString:@"audio-ak-spotify-com.akamaized.net/ad"] ||
            [abs containsString:@"doubleclick.net"] ||
            [abs containsString:@"googlesyndication.com"] ||
            [abs containsString:@"moatads.com"]);
}

static BOOL M420IsBootstrapOrUcsURL(NSURL *url) {
    if (!url) return NO;
    NSString *abs = url.absoluteString.lowercaseString;
    if (!abs) return NO;
    return ([abs containsString:@"/bootstrap/v1/bootstrap"] ||
            [abs containsString:@"/user-customization-service/v1/customize"]);
}

// Length-preserving Protobuf AccountAttributes patcher (safe against varint corruption)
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
                // bool_value (field 2, tag 0x10)
                if (subLen == 0x02 && pos + 3 < len && bytes[pos + 2] == 0x10) {
                    bytes[pos + 3] = targetVal ? 0x01 : 0x00;
                }
                // string_value "0"/"1" (field 4, tag 0x22, len 1)
                else if (subLen == 0x03 && pos + 4 < len &&
                         bytes[pos + 2] == 0x22 && bytes[pos + 3] == 0x01 &&
                         (bytes[pos + 4] == '0' || bytes[pos + 4] == '1')) {
                    bytes[pos + 4] = targetVal ? '1' : '0';
                }
            }
        }
    }
}

static void M420PatchAllProtoFlags(NSMutableData *data) {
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
    }
}

static NSMutableSet *M420SwizzledMethods(void) {
    static NSMutableSet *set = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        set = [NSMutableSet set];
    });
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
    if (delegate) {
        M420HookSessionDelegateClass([delegate class]);
    }
    return %orig;
}

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request
                            completionHandler:(void (^)(NSData *data, NSURLResponse *response, NSError *error))completionHandler {
    if (M420IsAdURL(request.URL)) {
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
        NSURLRequest *blocked = [NSURLRequest requestWithURL:[NSURL URLWithString:@"https://127.0.0.1/blocked"]];
        NSURLSessionDataTask *task = %orig(blocked);
        [task cancel];
        return task;
    }
    return %orig;
}

%end

#pragma mark - Legacy Product State & Player Restrictions Hooks

static NSString *M420OverrideProductState(NSString *key) {
    if (![key isKindOfClass:[NSString class]]) return nil;

    if (M420Bool(k420NoAds, YES)) {
        if ([key isEqualToString:@"ads"] ||
            [key isEqualToString:@"ad-formats-preroll-video"] ||
            [key isEqualToString:@"ad-formats-audio"]) {
            return @"0";
        }
    }

    if (M420Bool(k420OnDemand, YES)) {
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

#pragma mark - UI Themes, Liquid Glass, OLED & Shake Gesture

%hook UIWindow

- (void)didMoveToSuperview {
    %orig;
    if (M420Bool(k420AppleUI, YES)) self.tintColor = M420AccentColor();
}

- (void)makeKeyAndVisible {
    %orig;
    if (M420Bool(k420AppleUI, YES)) self.tintColor = M420AccentColor();
}

- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    %orig;
    if (motion == UIEventSubtypeMotionShake && M420Bool(k420ShakeMenu, YES)) {
        [[Mod420Presenter shared] openSettings];
    }
}

%end

%hook UIView

- (void)setBackgroundColor:(UIColor *)backgroundColor {
    if (backgroundColor && self.tag != 42097 && self.tag != 42098) {
        if (M420Bool(k420RecolorGreen, YES) && M420IsSpotifyGreen(backgroundColor)) {
            %orig(M420AccentColor());
            return;
        }
    }
    %orig;
}

- (void)didMoveToWindow {
    %orig;
    if (!self.window || self.tag == 42097 || self.tag == 42098) return;

    if (M420Bool(k420OLEDBlack, NO) && M420IsSpotifyDarkGray(self.backgroundColor)) {
        BOOL isLargeContainer = (self.bounds.size.width > 280.0 && self.bounds.size.height > 120.0);
        if (isLargeContainer ||
            [self isKindOfClass:[UITableView class]] ||
            [self isKindOfClass:[UICollectionView class]]) {
            self.backgroundColor = [UIColor blackColor];
        }
    }
}

%end

%hook UIButton

- (void)setTintColor:(UIColor *)tintColor {
    if (M420Bool(k420RecolorGreen, YES) && M420IsSpotifyGreen(tintColor)) {
        %orig(M420AccentColor());
        return;
    }
    %orig;
}

- (void)sendAction:(SEL)action to:(id)target forEvent:(UIEvent *)event {
    if (M420Bool(k420Haptics, YES)) {
        static UIImpactFeedbackGenerator *gen = nil;
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
        });
        [gen impactOccurred];
    }
    %orig;
}

%end

%hook UITabBar

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(k420AppleUI, YES)) return;

    self.tintColor = M420AccentColor();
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
    if (M420Bool(k420AppleUI, YES)) {
        self.tintColor = M420AccentColor();
        self.translucent = YES;
    }
}

%end

%hook UISlider

- (void)didMoveToWindow {
    %orig;
    if (M420Bool(k420AppleUI, YES)) {
        self.minimumTrackTintColor = M420AccentColor();
    }
}

%end

%hook UIImageView

- (void)layoutSubviews {
    %orig;
    if (!M420Bool(k420AppleUI, YES)) return;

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
