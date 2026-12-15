//
//  WCCardView.h
//  WordCards
//
//  学习页中间的大卡片：点一下翻面，往右拖是认识，往左拖是不认识。
//

#import <UIKit/UIKit.h>
#import "WCCard.h"

NS_ASSUME_NONNULL_BEGIN

@class WCCardView;

@protocol WCCardViewDelegate <NSObject>
/// 卡片已经飞出屏幕
- (void)cardView:(WCCardView *)cardView didFlyOutKnown:(BOOL)known;
@end

@interface WCCardView : UIView

@property (nonatomic, strong, readonly) WCCard *card;
@property (nonatomic, readonly) BOOL showingBack;

/// delegate 用 weak：卡片不应该让学习页一直活着
@property (nonatomic, weak, nullable) id<WCCardViewDelegate> delegate;
/// 每次翻面后调用。block 要 copy
@property (nonatomic, copy, nullable) void (^flipHandler)(BOOL showingBack);

- (instancetype)initWithCard:(WCCard *)card NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

- (void)flip;
/// 让卡片飞出去（按钮也用它），结束后通知 delegate
- (void)flyOutKnown:(BOOL)known;

@end

NS_ASSUME_NONNULL_END
