//
//  WCStudySession.h
//  WordCards
//
//  一轮学习：排好顺序的一组卡片，记下认识、不认识各几个。
//

#import <Foundation/Foundation.h>
#import "WCDeck.h"

NS_ASSUME_NONNULL_BEGIN

/// 一轮最多几张
extern NSUInteger const WCStudySessionMaxCards;

@interface WCStudySession : NSObject

@property (nonatomic, strong, readonly) WCDeck *deck;
@property (nonatomic, copy, readonly) NSArray<WCCard *> *cards;
@property (nonatomic, readonly) NSUInteger currentIndex;
@property (nonatomic, readonly, nullable) WCCard *currentCard;
@property (nonatomic, readonly, getter=isFinished) BOOL finished;

@property (nonatomic, readonly) NSInteger knownCount;
@property (nonatomic, readonly) NSInteger unknownCount;
/// 这一轮答错的卡片
@property (nonatomic, copy, readonly) NSArray<WCCard *> *missedCards;

- (instancetype)initWithDeck:(WCDeck *)deck;
- (instancetype)init NS_UNAVAILABLE;

- (void)answerCurrentCardKnown:(BOOL)known;

/// 学习顺序：答错的、新词、答对 1 次的、答对 2 次的；已掌握的不出现。全部掌握了就整组重来
+ (NSArray<WCCard *> *)studyOrderForCards:(NSArray<WCCard *> *)cards limit:(NSUInteger)limit;

@end

NS_ASSUME_NONNULL_END
