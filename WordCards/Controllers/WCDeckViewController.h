//
//  WCDeckViewController.h
//  WordCards
//
//  卡组详情：单词网格，底部「开始学习」。
//

#import <UIKit/UIKit.h>
#import "WCProgressStore.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCDeckViewController : UIViewController

- (instancetype)initWithDeck:(WCDeck *)deck store:(WCProgressStore *)store NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
