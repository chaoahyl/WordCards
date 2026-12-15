//
//  WCCard.h
//  WordCards
//
//  一张单词卡：单词、中文意思、例句，以及熟悉程度。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 卡片在网格里显示的状态，由 seen 和 level 算出来
typedef NS_ENUM(NSInteger, WCCardState) {
    WCCardStateNew,        // 还没学过
    WCCardStateWrong,      // 上次答错
    WCCardStateFamiliar,   // 答对 1 次
    WCCardStateKnown,      // 连续答对 2 次
    WCCardStateMastered,   // 连续答对 3 次，不再出现在学习里
};

/// 熟悉程度最高到 3
extern NSInteger const WCCardMaxLevel;

@interface WCCard : NSObject <NSSecureCoding>

@property (nonatomic, copy) NSString *word;
@property (nonatomic, copy) NSString *meaning;
@property (nonatomic, copy) NSString *example;

/// 熟悉程度 0–3：答对加 1，答错回到 0。外面只能读，改要用 markKnown / markUnknown
@property (nonatomic, readonly) NSInteger level;
/// 学过没有
@property (nonatomic, readonly) BOOL seen;
@property (nonatomic, readonly) WCCardState state;

- (instancetype)initWithWord:(NSString *)word
                     meaning:(NSString *)meaning
                     example:(nullable NSString *)example NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (void)markKnown;
- (void)markUnknown;

@end

NS_ASSUME_NONNULL_END
