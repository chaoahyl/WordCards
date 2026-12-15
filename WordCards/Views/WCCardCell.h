//
//  WCCardCell.h
//  WordCards
//
//  卡组网格里的一格：显示单词，底色表示熟悉程度；点一下翻过来看意思。
//

#import <UIKit/UIKit.h>
#import "WCCard.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCCardCell : UICollectionViewCell

@property (class, nonatomic, readonly) NSString *reuseIdentifier;

- (void)configureWithCard:(WCCard *)card;
- (void)flip;

@end

NS_ASSUME_NONNULL_END
