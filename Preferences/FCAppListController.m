// Copyright (c) 2026 ichitaso. All rights reserved.
// Not covered by the Apache License; see LICENSE-AppList.

#import "FCAppListController.h"

@implementation FCAppListController

- (NSString *)appListPrefix {
    return [self.specifier propertyForKey:@"appListPrefix"] ?: @"";
}

- (void)loadApplicationSpecifiers {
    NSArray *displayIdentifiers = [(__bridge_transfer NSSet *)SBSCopyDisplayIdentifiers() allObjects];
    NSMutableDictionary *apps = [NSMutableDictionary new];
    
    for (NSString *appIdentifier in displayIdentifiers) {
        NSString *appName = SBSCopyLocalizedApplicationNameForDisplayIdentifier(appIdentifier);
        if (appName) {
            apps[appIdentifier] = appName;
        }
    }
    
    NSDictionary *trimmedApps = [self trimDataSource:[apps copy]];
    
    Class LSApplicationProxyClass = NSClassFromString(@"LSApplicationProxy");
    NSMutableDictionary *appTypeCache = [NSMutableDictionary dictionaryWithCapacity:trimmedApps.count];
    
    [trimmedApps enumerateKeysAndObjectsUsingBlock:^(NSString *identifier, NSString *name, BOOL *stop) {
        LSApplicationProxy *proxy = [LSApplicationProxyClass applicationProxyForIdentifier:identifier];
        appTypeCache[identifier] = proxy.applicationType ?: @"User";
    }];
    
    _userSpecifiers = [self sortedSpecifiersForApplications:[self filterApplications:trimmedApps byType:appTypeCache isSystem:NO]];
    _systemSpecifiers = [self sortedSpecifiersForApplications:[self filterApplications:trimmedApps byType:appTypeCache isSystem:YES]];
}

- (NSArray *)specifiers {
    if (_specifiers == nil) {
        NSMutableArray *specifiers = [NSMutableArray array];

        if (!_userSpecifiers) {
            [self loadApplicationSpecifiers];
        }
        BOOL isSearching = [self shouldHideApplicationSpecifiers];

        // User Applications
        NSArray *userSpecifiers = _userSpecifiers;
        if (isSearching) {
            userSpecifiers = [self filterSpecifiers:userSpecifiers bySearchKey:_searchKey];
        }
        
        if (userSpecifiers.count > 0) {
            [specifiers addObject:[PSSpecifier preferenceSpecifierNamed:@"User Applications"
                                                                 target:self
                                                                    set:NULL
                                                                    get:NULL
                                                                 detail:Nil
                                                                   cell:PSGroupCell
                                                                   edit:Nil]];
            [specifiers addObjectsFromArray:userSpecifiers];
        }
        
        // System Applications
        NSArray *systemSpecifiers = _systemSpecifiers;
        if (isSearching) {
            systemSpecifiers = [self filterSpecifiers:systemSpecifiers bySearchKey:_searchKey];
        }
        
        if (systemSpecifiers.count > 0) {
            [specifiers addObject:[PSSpecifier preferenceSpecifierNamed:@"System Applications"
                                                                 target:self
                                                                    set:NULL
                                                                    get:NULL
                                                                 detail:Nil
                                                                   cell:PSGroupCell
                                                                   edit:Nil]];
            [specifiers addObjectsFromArray:systemSpecifiers];
        }
        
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
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSDictionary *prefs = [[NSDictionary alloc] initWithContentsOfFile:PREF_PATH];
    return prefs[[specifier propertyForKey:@"key"]]?:[specifier propertyForKey:@"default"];
}

- (NSArray *)filterSpecifiers:(NSArray *)specifiers bySearchKey:(NSString *)searchKey {
    if (!searchKey || searchKey.length == 0) return specifiers;
    
    NSMutableArray *filtered = [NSMutableArray array];
    for (PSSpecifier *specifier in specifiers) {
        NSRange range = [specifier.name rangeOfString:searchKey
                                              options:NSCaseInsensitiveSearch
                                                range:NSMakeRange(0, specifier.name.length)
                                               locale:[NSLocale currentLocale]];
        if (range.location != NSNotFound) {
            [filtered addObject:specifier];
        }
    }
    return [filtered copy];
}

- (NSDictionary *)trimDataSource:(NSDictionary *)dataSource {
    NSMutableDictionary *mutableDict = [dataSource mutableCopy];
    
    NSArray *bannedIdentifiers = @[
        @"com.apple.AdSheet",
        @"com.apple.AdSheetPhone",
        @"com.apple.AdSheetPad",
        @"com.apple.DataActivation",
        @"com.apple.DemoApp",
        @"com.apple.fieldtest",
        @"com.apple.iosdiagnostics",
        @"com.apple.iphoneos.iPodOut",
        @"com.apple.TrustMe",
        @"com.apple.WebSheet",
        @"com.apple.springboard",
        @"com.apple.purplebuddy",
        @"com.apple.datadetectors.DDActionsService",
        @"com.apple.FacebookAccountMigrationDialog",
        @"com.apple.iad.iAdOptOut",
        @"com.apple.ios.StoreKitUIService",
        @"com.apple.TextInput.kbd",
        @"com.apple.MailCompositionService",
        @"com.apple.mobilesms.compose",
        @"com.apple.quicklook.quicklookd",
        @"com.apple.ShoeboxUIService",
        @"com.apple.social.remoteui.SocialUIService",
        @"com.apple.WebViewService",
        @"com.apple.gamecenter.GameCenterUIService",
        @"com.apple.appleaccount.AACredentialRecoveryDialog",
        @"com.apple.CompassCalibrationViewService",
        @"com.apple.WebContentFilter.remoteUI.WebContentAnalysisUI",
        @"com.apple.PassbookUIService",
        @"com.apple.uikit.PrintStatus",
        @"com.apple.Copilot",
        @"com.apple.MusicUIService",
        @"com.apple.AccountAuthenticationDialog",
        @"com.apple.MobileReplayer",
        @"com.apple.SiriViewService",
        @"com.apple.TencentWeiboAccountMigrationDialog",
        @"com.apple.AskPermissionUI",
        @"com.apple.Diagnostics",
        @"com.apple.GameController",
        @"com.apple.HealthPrivacyService",
        @"com.apple.InCallService",
        @"com.apple.mobilesms.notification",
        @"com.apple.PhotosViewService",
        @"com.apple.PreBoard",
        @"com.apple.PrintKit.Print-Center",
        @"com.apple.SharedWebCredentialViewService",
        @"com.apple.share",
        @"com.apple.CoreAuthUI",
        @"com.apple.webapp",
        @"com.apple.webapp1",
        @"com.apple.family",
    ];
    
    [mutableDict removeObjectsForKeys:bannedIdentifiers];
    
    return [mutableDict copy];
}

- (NSDictionary *)filterApplications:(NSDictionary *)apps byType:(NSDictionary *)typeCache isSystem:(BOOL)wantSystem {
    NSMutableDictionary *result = [NSMutableDictionary dictionaryWithCapacity:apps.count];
    [apps enumerateKeysAndObjectsUsingBlock:^(NSString *identifier, NSString *name, BOOL *stop) {
        BOOL isSystemApp = [typeCache[identifier] isEqualToString:@"System"];
        if (isSystemApp == wantSystem) {
            result[identifier] = name;
        }
    }];
    return [result copy];
}

- (NSArray *)sortedSpecifiersForApplications:(NSDictionary *)apps {
    NSMutableArray *result = [NSMutableArray arrayWithCapacity:apps.count];
    
    NSString *prefix = [self appListPrefix];
    
    [apps enumerateKeysAndObjectsUsingBlock:^(NSString *displayIdentifier, NSString *displayName, BOOL *stop) {
        NSString *prefKey = [prefix stringByAppendingString:displayIdentifier];
        
        PSSpecifier *spec = [PSSpecifier preferenceSpecifierNamed:displayName
                                                           target:self
                                                              set:@selector(setPreferenceValue:specifier:)
                                                              get:@selector(readPreferenceValue:)
                                                           detail:Nil
                                                             cell:PSSwitchCell
                                                             edit:Nil];
        spec.identifier = prefKey;
        [spec setProperty:displayIdentifier forKey:@"appIDForLazyIcon"];
        [spec setProperty:@YES forKey:@"useLazyIcons"];
        [spec setProperty:prefKey forKey:@"key"];
        [spec setProperty:@NO forKey:@"default"];
        [spec setProperty:[FCSwitchTableCell class] forKey:@"cellClass"];
        [spec setProperty:displayIdentifier forKey:@"cellSubtitleText"];
        [result addObject:spec];
    }];
    
    NSSortDescriptor *sort = [NSSortDescriptor sortDescriptorWithKey:@"name"
                                                           ascending:YES
                                                            selector:@selector(caseInsensitiveCompare:)];
    return [result sortedArrayUsingDescriptors:@[sort]];
}

- (BOOL)shouldHideApplicationSpecifiers {
    if (_searchKey) {
        return ![_searchKey isEqualToString:@""];
    }
    return NO;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    [self _setUpSearchBar];
}

- (void)_setUpSearchBar {
    _searchController = [[UISearchController alloc] initWithSearchResultsController:nil];
    _searchController.searchResultsUpdater = self;
    _searchController.obscuresBackgroundDuringPresentation = NO;
    _searchController.hidesNavigationBarDuringPresentation = YES;
    self.navigationItem.searchController = _searchController;
    self.navigationItem.hidesSearchBarWhenScrolling = YES;
}

- (void)updateSearchResultsForSearchController:(UISearchController *)searchController {
    // Called on the main thread
    _searchKey = searchController.searchBar.text;
    [self reloadSpecifiers];
}

@end
