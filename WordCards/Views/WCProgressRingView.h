//
//  WCProgressRingView.h
//  WordCards
//
//  卡组列表右边的进度圆环，用 CAShapeLayer 画。
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface WCProgressRingView : UIView

/// 0–1，改了会有动画
@property (nonatomic) CGFloat progress;

@end

NS_ASSUME_NONNULL_END
