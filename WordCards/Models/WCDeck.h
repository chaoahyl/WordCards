//
//  WCDeck.h
//  WordCards
//
//  一组单词卡，比如「日常英语」。
//

#import <Foundation/Foundation.h>
#import "WCCard.h"

NS_ASSUME_NONNULL_BEGIN

@interface WCDeck : NSObject <NSSecureCoding>

@property (nonatomic, copy, readonly) NSString *deckID;
@property (nonatomic, copy, readonly) NSString *title;
/// SF Symbols 图标名
@property (nonatomic, copy, readonly) NSString *symbolName;
/// 对外是不可变数组，里面用可变数组存
@property (nonatomic, copy, readonly) NSArray<WCCard *> *cards;

- (instancetype)initWithID:(NSString *)deckID
                     title:(NSString *)title
                symbolName:(NSString *)symbolName
                     cards:(NSArray<WCCard *> *)cards NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// App 里自带的两组词（Decks.plist）
+ (NSArray<WCDeck *> *)bundledDecks;
+ (NSArray<WCDeck *> *)decksFromPlistAtURL:(NSURL *)url;

- (void)addCard:(WCCard *)card;
- (void)removeCard:(WCCard *)card;

- (NSInteger)countOfCardsInState:(WCCardState)state;
/// 整组的熟练度 0–1：所有卡片的熟悉程度加起来，除以满分
@property (nonatomic, readonly) double progress;

@end

NS_ASSUME_NONNULL_END
