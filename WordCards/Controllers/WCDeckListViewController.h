//
//  WCDeckListViewController.h
//  WordCards
//
//  首页：卡组列表。
//

#import <UIKit/UIKit.h>
#import "WCProgressStore.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCDeckListViewController : UITableViewController

- (instancetype)initWithStore:(WCProgressStore *)store NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithStyle:(UITableViewStyle)style NS_UNAVAILABLE;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
