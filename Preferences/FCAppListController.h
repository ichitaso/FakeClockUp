// Copyright (c) 2026 ichitaso. All rights reserved.
// Not covered by the Apache License; see LICENSE-AppList.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "Preferences.h"

#if __cplusplus
extern "C" {
#endif
    CFSetRef SBSCopyDisplayIdentifiers();
    NSString *SBSCopyLocalizedApplicationNameForDisplayIdentifier(NSString *identifier) NS_RETURNS_RETAINED;
    mach_port_t SBSSpringBoardServerPort();
    int SBBundlePathForDisplayIdentifier(mach_port_t port, const char *identifier, char *path);
#if __cplusplus
}
#endif

@interface LSApplicationProxy : NSObject
+ (instancetype)applicationProxyForIdentifier:(NSString *)applicationIdentifier;
@property (nonatomic, readonly) NSString *applicationType;
@end
 
@interface FCAppListController : PSListController <UISearchResultsUpdating> {
    UISearchController *_searchController;
    NSString *_searchKey;
    // Built once, filtered while searching
    NSArray *_userSpecifiers;
    NSArray *_systemSpecifiers;
}
- (NSArray *)specifiers;
- (void)loadApplicationSpecifiers;
- (NSDictionary *)trimDataSource:(NSDictionary *)dataSource;
- (NSDictionary *)filterApplications:(NSDictionary *)apps byType:(NSDictionary *)typeCache isSystem:(BOOL)wantSystem;
- (NSArray *)sortedSpecifiersForApplications:(NSDictionary *)apps;
- (NSArray *)filterSpecifiers:(NSArray *)specifiers bySearchKey:(NSString *)searchKey;
// Prefix key
- (NSString *)appListPrefix;
// Search Bar
- (void)_setUpSearchBar;
- (BOOL)shouldHideApplicationSpecifiers;
@end
