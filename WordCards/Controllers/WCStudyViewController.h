//
//  WCStudyViewController.h
//  WordCards
//
//  学习页：一张一张翻卡片。
//

#import <UIKit/UIKit.h>
#import "WCStudySession.h"
#import "WCProgressStore.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCStudyViewController : UIViewController

- (instancetype)initWithSession:(WCStudySession *)session store:(WCProgressStore *)store NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
