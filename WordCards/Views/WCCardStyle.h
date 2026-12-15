//
//  WCCardStyle.h
//  WordCards
//
//  每种状态的名字和颜色，网格和图例共用。
//

#import <UIKit/UIKit.h>
#import "WCCard.h"

NS_ASSUME_NONNULL_BEGIN

UIKIT_EXTERN NSString *WCCardStateTitle(WCCardState state);
UIKIT_EXTERN UIColor *WCCardStateColor(WCCardState state);

/// 「● 新词 20  ● 答错 2 …」这样一行图例
UIKIT_EXTERN NSAttributedString *WCCardStateLegend(NSArray<NSNumber *> *counts, UIFont *font);

NS_ASSUME_NONNULL_END
