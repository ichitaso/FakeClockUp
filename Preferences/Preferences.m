#import "Preferences.h"
#import "FCAppListController.h"
#import <Preferences/PSTableCell.h>
#import <SafariServices/SafariServices.h>
#import <spawn.h>
#import "Image.h"

static UIImage *decodeAndResizeBase64Image(NSString *base64String, CGFloat imageSize, CGFloat radius) {
    NSData *imageData = [NSData dataWithContentsOfURL:[NSURL URLWithString:base64String] options:NSDataReadingUncached error:nil];
    UIImage *image = [UIImage imageWithData:imageData];
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(imageSize, imageSize)];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull context) {
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, imageSize, imageSize) cornerRadius:radius] addClip];
        [image drawInRect:CGRectMake(0, 0, imageSize, imageSize)];
    }];
}

@implementation FCSwitchTableCell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier specifier:specifier];
    if (self) {
        [((UISwitch *)[self control]) setOnTintColor:SettingsColor(1)];
    }
    return self;
}
@end

// Made once per image, reused on reload
static UIImage *creditIcon(NSString *base64String) {
    static NSMutableDictionary *cache;
    if (!cache) cache = [NSMutableDictionary dictionary];
    UIImage *image = cache[base64String];
    if (!image) {
        image = decodeAndResizeBase64Image(base64String, 29.0, 14.5);
        cache[base64String] = image;
    }
    return image;
}

// Reset cell
@interface FCCustomButtonCell : PSTableCell
@end

@implementation FCCustomButtonCell
- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
        self.textLabel.textColor = PSDarkColor(1.0);
        self.textLabel.highlightedTextColor = PSDarkColor(0.8);
    } else {
        self.textLabel.textColor = PSTableColor(1.0);
        self.textLabel.highlightedTextColor = PSTableColor(0.8);
    }
}
@end

// Credit cell
@interface FCCustomLinkCell : PSTableCell
@end

@implementation FCCustomLinkCell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    return [super initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:reuseIdentifier specifier:specifier];
}

- (void)refreshCellContentsWithSpecifier:(PSSpecifier *)specifier {
    [super refreshCellContentsWithSpecifier:specifier];
    // PSTableCell clears accessoryView on reload; set it every refresh
    static UIImage *twitterImage;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        twitterImage = decodeAndResizeBase64Image(b64Twitter, 30, 0);
    });
    self.accessoryView = [[UIImageView alloc] initWithImage:twitterImage];
    UIListContentConfiguration *config = [UIListContentConfiguration subtitleCellConfiguration];
    config.text = specifier.name;
    config.textProperties.color = [UIColor labelColor];
    NSString *subtitle = specifier.properties[@"subtitle"];
    if (subtitle) {
        config.secondaryText = [NSString stringWithFormat:@"@%@", subtitle];
        config.secondaryTextProperties.color = [UIColor colorWithWhite:142.f / 255.f alpha:1.f];
    }
    config.image = specifier.properties[@"iconImage"];
    self.contentConfiguration = config;
}
@end

static void easy_spawn(const char * args[]) {
    pid_t pid;
    int status;
    posix_spawn(&pid, args[0], NULL, NULL, (char * const*)args, NULL);
    waitpid(pid, &status, WEXITED);
}

@interface FakeClockUpSettingsController : PSListController
@property (nonatomic, strong) UIButton *respringButton;
@property (nonatomic, assign) BOOL didAnimateTitleChange;
- (NSArray *)specifiers;
@end

@implementation FakeClockUpSettingsController

- (NSArray *)specifiers {
    if (_specifiers == nil) {
        NSMutableArray *specifiers = [NSMutableArray array];
        PSSpecifier *spec;

        NSDictionary *dict = [[NSDictionary alloc] initWithContentsOfFile:PREF_PATH];
        BOOL whitelist = (BOOL)[dict[kWhitelistMode] ?: @YES boolValue];
        NSString *prefix = whitelist ? kEnablePrefix : kDisablePrefix;

        // Settings
        spec = [PSSpecifier preferenceSpecifierNamed:@"Settings"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSGroupCell
                                                edit:Nil];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Enabled"
                                              target:self
                                                 set:@selector(setPreferenceValue:specifier:)
                                                 get:@selector(readPreferenceValue:)
                                              detail:Nil
                                                cell:PSSwitchCell
                                                edit:Nil];
        [spec setProperty:@"isEnabled" forKey:@"key"];
        [spec setProperty:@YES forKey:@"default"];
        [spec setProperty:[FCSwitchTableCell class] forKey:@"cellClass"];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Animation Speed"
                                              target:self
                                                 set:@selector(setPreferenceValue:specifier:)
                                                 get:@selector(readPreferenceValue:)
                                              detail:NSClassFromString(@"PSListItemsController")
                                                cell:PSLinkListCell
                                                edit:Nil];
        [spec setProperty:@"duration" forKey:@"key"];
        [spec setProperty:@"0.4" forKey:@"default"];
        [spec setValues:@[@"0.1", @"0.2", @"0.3", @"0.4", @"0.5", @"0.6", @"0.7", @"0.8", @"0.9", @"1.0",
                          @"2.0", @"3.0", @"4.0", @"5.0", @"6.0", @"7.0", @"8.0", @"9.0", @"10.0"]
                 titles:@[@"x10.0", @"x 5.0", @"x 3.3", @"x 2.5", @"x 2.0", @"x 1.6", @"x 1.4", @"x 1.2", @"x 1.1", @"x 1.0",
                          @"x 1/2", @"x 1/3", @"x 1/4", @"x 1/5", @"x 1/6", @"x 1/7", @"x 1/8", @"x 1/9", @"x 1/10"]];
        [specifiers addObject:spec];
        
        spec = [PSSpecifier emptyGroupSpecifier];
        [specifiers addObject:spec];
        
        spec = [PSSpecifier preferenceSpecifierNamed:@"Disable in SpringBoard"
                                              target:self
                                                 set:@selector(setPreferenceValue:specifier:)
                                                 get:@selector(readPreferenceValue:)
                                              detail:Nil
                                                cell:PSSwitchCell
                                                edit:Nil];
        [spec setProperty:@"disableSB" forKey:@"key"];
        [spec setProperty:@NO forKey:@"default"];
        [spec setProperty:[FCSwitchTableCell class] forKey:@"cellClass"];
        [specifiers addObject:spec];

        // Applications
        spec = [PSSpecifier preferenceSpecifierNamed:(whitelist ? @"Enabled Applications" : @"Disabled Applications")
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSGroupCell
                                                edit:Nil];
        [spec setProperty:(whitelist ? @"FakeClockUp works only in the selected apps."
                                     : @"FakeClockUp is disabled in the selected apps.")
                   forKey:@"footerText"];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Whitelist Mode"
                                              target:self
                                                 set:@selector(setPreferenceValue:specifier:)
                                                 get:@selector(readPreferenceValue:)
                                              detail:Nil
                                                cell:PSSwitchCell
                                                edit:Nil];
        [spec setProperty:kWhitelistMode forKey:@"key"];
        [spec setProperty:@YES forKey:@"default"];
        [spec setProperty:[FCSwitchTableCell class] forKey:@"cellClass"];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:(whitelist ? @"Enabled Applications" : @"Disabled Applications")
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:[FCAppListController class]
                                                cell:PSLinkCell
                                                edit:Nil];
        [spec setProperty:prefix forKey:@"appListPrefix"];
        [specifiers addObject:spec];
        
        spec = [PSSpecifier emptyGroupSpecifier];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Reset Settings"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSButtonCell
                                                edit:Nil];

        spec->action = @selector(resetSettings);
        [spec setProperty:@2 forKey:@"alignment"];
        [spec setProperty:[UIImage systemImageNamed:@"trash"] forKey:@"iconImage"];
        [spec setProperty:[FCCustomButtonCell class] forKey:@"cellClass"];
        [specifiers addObject:spec];

        // Credits
        spec = [PSSpecifier preferenceSpecifierNamed:@"Credits"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSGroupCell
                                                edit:Nil];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Developed by ichitaso"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSButtonCell
                                                edit:Nil];
        spec->action = @selector(openTwitter:);
        [spec setProperty:@"ichitaso" forKey:@"subtitle"];
        [spec setProperty:[FCCustomLinkCell class] forKey:@"cellClass"];
        [spec setProperty:creditIcon(b64ichitaso) forKey:@"iconImage"];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Original by Yusuke Ito"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSButtonCell
                                                edit:Nil];
        spec->action = @selector(openTwitter:);
        [spec setProperty:@"novi_" forKey:@"subtitle"];
        [spec setProperty:[FCCustomLinkCell class] forKey:@"cellClass"];
        [spec setProperty:creditIcon(b64novi) forKey:@"iconImage"];
        [specifiers addObject:spec];

        spec = [PSSpecifier emptyGroupSpecifier];
        [specifiers addObject:spec];

        spec = [PSSpecifier preferenceSpecifierNamed:@"Other Tweaks"
                                              target:self
                                                 set:NULL
                                                 get:NULL
                                              detail:Nil
                                                cell:PSLinkCell
                                                edit:Nil];
        spec->action = @selector(openDonate);
        [spec setProperty:@2 forKey:@"alignment"];
        [spec setProperty:[UIImage systemImageNamed:@"sparkles.rectangle.stack"] forKey:@"iconImage"];
        [spec setProperty:[FCCustomButtonCell class] forKey:@"cellClass"];
        [specifiers addObject:spec];

        spec = [PSSpecifier emptyGroupSpecifier];
        [spec setProperty:@1 forKey:@"footerAlignment"];
        [spec setProperty:CREDITS forKey:@"footerText"];
        [specifiers addObject:spec];

        _specifiers = [specifiers copy];
    }
    return _specifiers;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (!key) return;

    NSMutableDictionary *prefs = [[NSMutableDictionary alloc] initWithContentsOfFile:PREF_PATH]?:[NSMutableDictionary dictionary];
    [prefs setObject:value forKey:key];
    [prefs writeToFile:PREF_PATH atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFSTR(Notify_Preferences), NULL, NULL, YES);
    
    if ([key isEqualToString:kWhitelistMode]) {
        [self reloadSpecifiers];
    }
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *prefs = [[NSDictionary alloc] initWithContentsOfFile:PREF_PATH];
    return prefs[[specifier propertyForKey:@"key"]]?:[specifier propertyForKey:@"default"];
}

- (void)respring {
    easy_spawn((const char *[]){jbroot("/usr/bin/killall"), "backboardd", NULL});
}

- (void)resetSettings {
    UIAlertController *alertController =
    [UIAlertController alertControllerWithTitle:@"Reset settings?"
                                        message:@"This deletes the settings file and restores the defaults."
                                 preferredStyle:UIAlertControllerStyleAlert];

    [alertController addAction:[UIAlertAction actionWithTitle:@"Reset"
                                                        style:UIAlertActionStyleDestructive
                                                      handler:^(UIAlertAction *action) {
        [[NSFileManager defaultManager] removeItemAtPath:PREF_PATH error:nil];
        [self reloadSpecifiers];
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFSTR(Notify_Preferences), NULL, NULL, YES);
    }]];

    [alertController addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                                        style:UIAlertActionStyleDefault
                                                      handler:nil]];

    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)openDonate {
    [self openURLInBrowser:@"https://cydia.ichitaso.com/donation.html"];
}

- (void)openTwitter:(PSSpecifier *)specifier {
    NSString *twitterID = [specifier propertyForKey:@"subtitle"];

    UIAlertController *alert =
    [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"Follow @%@", twitterID]
                                        message:nil
                                 preferredStyle:UIAlertControllerStyleActionSheet];

    if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"twitter://"]]) {
        [alert addAction:[UIAlertAction actionWithTitle:@"Open in X (Twitter)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[NSString stringWithFormat:@"twitter://user?screen_name=%@", twitterID]]
                                               options:@{}
                                     completionHandler:nil];
        }]];
    }

    [alert addAction:[UIAlertAction actionWithTitle:@"Open X in Browser" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self openURLInBrowser:[NSString stringWithFormat:@"https://x.com/%@", twitterID]];
    }]];

    if ([twitterID isEqualToString:@"ichitaso"] && [[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"bluesky://"]]) {
        [alert addAction:[UIAlertAction actionWithTitle:@"Open in Bluesky" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"bluesky://profile/ichitaso.com"]
                                               options:@{}
                                     completionHandler:nil];
        }]];
    }

    if ([twitterID isEqualToString:@"ichitaso"]) {
        [alert addAction:[UIAlertAction actionWithTitle:@"Open Bluesky in Browser" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self openURLInBrowser:@"https://bsky.app/profile/ichitaso.com"];
            });
        }]];
    }

    // Fix Crash for iPad
    if (UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        alert.popoverPresentationController.sourceView = self.view;
        alert.popoverPresentationController.sourceRect = self.view.bounds;
        alert.popoverPresentationController.permittedArrowDirections = 0;
    } else {
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleDefault handler:nil]];
    }

    [self presentViewController:alert animated:YES completion:nil];
}

- (void)openURLInBrowser:(NSString *)url {
    SFSafariViewController *safari = [[SFSafariViewController alloc] initWithURL:[NSURL URLWithString:url]];
    [self presentViewController:safari animated:YES completion:nil];
}

- (void)loadView {
    [super loadView];
    UINavigationItem *navigationItem = self.navigationItem;
    // Right button
    self.respringButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.respringButton setTitle:@"Respring" forState:UIControlStateNormal];
    self.respringButton.titleLabel.font = [UIFont systemFontOfSize:17];
    [self.respringButton addTarget:self action:@selector(respring) forControlEvents:UIControlEventTouchUpInside];

    UIBarButtonItem *rightBarButton = [[UIBarButtonItem alloc] initWithCustomView:self.respringButton];
    [navigationItem setRightBarButtonItem:rightBarButton];

    navigationItem.titleView = [self logoView];

    // Header
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 120)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *title = [self headerLabel:TWEAK_TITLE font:[UIFont fontWithName:@"HelveticaNeue-Thin" size:40] y:20 height:50 width:header.frame.size.width];
    title.textColor = [UIColor labelColor];
    [header addSubview:title];
    [header addSubview:[self headerLabel:TWEAK_DESCRIPTION font:[UIFont fontWithName:@"HelveticaNeue-Light" size:15] y:76 height:20 width:header.frame.size.width]];
    [header addSubview:[self headerLabel:[NSString stringWithFormat:@"v%@", @(OS_STRINGIFY(VERSION))] font:[UIFont fontWithName:@"HelveticaNeue-Light" size:15] y:98 height:20 width:header.frame.size.width]];

    self.table.tableHeaderView = header;
}

- (UIImageView *)logoView {
    UIImageView *logo = [[UIImageView alloc] initWithImage:decodeAndResizeBase64Image(b64Logo, 44, 0)];
    logo.contentMode = UIViewContentModeScaleAspectFit;
    return logo;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    // Title and version once the header title is hidden
    BOOL showTitle = scrollView.contentOffset.y + scrollView.adjustedContentInset.top > 70;
    if (showTitle == self.didAnimateTitleChange) return;
    self.didAnimateTitleChange = showTitle;

    UIView *newView = showTitle ? [self titleVersionView] : [self logoView];
    CGFloat barHeight = CGRectGetHeight(self.navigationController.navigationBar.frame);
    newView.transform = CGAffineTransformMakeTranslation(0, showTitle ? -barHeight : barHeight);
    [UIView transitionWithView:self.navigationItem.titleView
                      duration:0.3
                       options:UIViewAnimationOptionTransitionFlipFromTop
                    animations:^{
                        self.navigationItem.titleView = newView;
                        newView.transform = CGAffineTransformIdentity;
                    } completion:nil];
}

- (UIView *)titleVersionView {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = TWEAK_TITLE;
    titleLabel.font = [UIFont systemFontOfSize:14];
    titleLabel.textColor = [UIColor labelColor];
    [titleLabel sizeToFit];

    UILabel *versionLabel = [[UILabel alloc] init];
    versionLabel.text = [NSString stringWithFormat:@"Version %@", @(OS_STRINGIFY(VERSION))];
    versionLabel.font = [UIFont systemFontOfSize:10];
    versionLabel.textColor = [UIColor grayColor];
    [versionLabel sizeToFit];

    CGFloat width = MAX(titleLabel.frame.size.width, versionLabel.frame.size.width);
    UIView *titleView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, titleLabel.frame.size.height + versionLabel.frame.size.height)];
    titleLabel.center = CGPointMake(width / 2, titleLabel.frame.size.height / 2);
    versionLabel.center = CGPointMake(width / 2, titleLabel.frame.size.height + versionLabel.frame.size.height / 2);
    [titleView addSubview:titleLabel];
    [titleView addSubview:versionLabel];
    return titleView;
}

- (UILabel *)headerLabel:(NSString *)text font:(UIFont *)font y:(CGFloat)y height:(CGFloat)height width:(CGFloat)width {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, y, width, height)];
    label.text = text;
    label.font = font;
    label.textColor = [UIColor grayColor];
    label.textAlignment = NSTextAlignmentCenter;
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    return label;
}

@end
