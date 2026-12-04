#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <Preferences/PSSwitchTableCell.h>
#import <os/base.h>
#import "../Common.h"

@interface PSSpecifier (Private)
- (void)setValues:(NSArray *)values titles:(NSArray *)titles;
@end

@interface PSSubtitleSwitchTableCell : PSSwitchTableCell
@end

@interface FCSwitchTableCell : PSSubtitleSwitchTableCell
@end
