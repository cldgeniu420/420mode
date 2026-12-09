#import <UIKit/UIKit.h>

static UIColor *AppleMusicRed(void) {
    return [UIColor colorWithRed:0.980 green:0.176 blue:0.282 alpha:1.0]; // #FA2D48
}

%hook UIWindow

- (void)didMoveToSuperview {
    %orig;
    self.tintColor = AppleMusicRed();
}

- (void)makeKeyAndVisible {
    %orig;
    self.tintColor = AppleMusicRed();
}

%end

%hook UITabBar

- (void)layoutSubviews {
    %orig;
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
    self.tintColor = AppleMusicRed();
    self.translucent = YES;
}

%end

%hook UISlider

- (void)didMoveToWindow {
    %orig;
    self.minimumTrackTintColor = AppleMusicRed();
}

%end

%hook UIImageView

- (void)layoutSubviews {
    %orig;
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    // Скругление квадратных обложек альбомов и треков в стиле Apple Music
    if (w >= 44.0 && w <= 380.0 && fabs(w - h) < 2.0) {
        if (self.layer.cornerRadius < 6.0 && self.layer.cornerRadius != w / 2.0) {
            self.layer.cornerRadius = (w > 180.0) ? 14.0 : 8.0;
            self.layer.cornerCurve = kCACornerCurveContinuous;
            self.clipsToBounds = YES;
        }
    }
}

%end
