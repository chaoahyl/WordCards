//
//  WCStudySession.m
//  WordCards
//

#import "WCStudySession.h"

NSUInteger const WCStudySessionMaxCards = 20;

@interface WCStudySession ()
@property (nonatomic, readwrite) NSUInteger currentIndex;
@property (nonatomic, readwrite) NSInteger knownCount;
@property (nonatomic, readwrite) NSInteger unknownCount;
@property (nonatomic, strong) NSMutableArray<WCCard *> *missed;
@end

@implementation WCStudySession

- (instancetype)initWithDeck:(WCDeck *)deck {
    self = [super init];
    if (self) {
        _deck = deck;
        _cards = [WCStudySession studyOrderForCards:deck.cards limit:WCStudySessionMaxCards];
        _missed = [NSMutableArray array];
    }
    return self;
}

+ (NSArray<WCCard *> *)studyOrderForCards:(NSArray<WCCard *> *)cards limit:(NSUInteger)limit {
    NSArray<NSNumber *> *order = @[@(WCCardStateWrong), @(WCCardStateNew),
                                   @(WCCardStateFamiliar), @(WCCardStateKnown)];
    NSMutableArray<WCCard *> *result = [NSMutableArray array];
    for (NSNumber *state in order) {
        for (WCCard *card in cards) {
            if (card.state == state.integerValue) {
                [result addObject:card];
            }
        }
    }
    if (result.count == 0) {
        [result addObjectsFromArray:cards];
    }
    if (result.count > limit) {
        return [result subarrayWithRange:NSMakeRange(0, limit)];
    }
    return [result copy];
}

- (WCCard *)currentCard {
    return self.finished ? nil : self.cards[self.currentIndex];
}

- (BOOL)isFinished {
    return self.currentIndex >= self.cards.count;
}

- (NSArray<WCCard *> *)missedCards {
    return [self.missed copy];
}

- (void)answerCurrentCardKnown:(BOOL)known {
    WCCard *card = self.currentCard;
    if (card == nil) {
        return;
    }
    if (known) {
        [card markKnown];
        self.knownCount += 1;
    } else {
        [card markUnknown];
        self.unknownCount += 1;
        [self.missed addObject:card];
    }
    self.currentIndex += 1;
}

@end
