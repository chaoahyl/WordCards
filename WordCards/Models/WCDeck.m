//
//  WCDeck.m
//  WordCards
//

#import "WCDeck.h"

@interface WCDeck ()
@property (nonatomic, strong) NSMutableArray<WCCard *> *mutableCards;
@end

@implementation WCDeck

- (instancetype)initWithID:(NSString *)deckID title:(NSString *)title symbolName:(NSString *)symbolName cards:(NSArray<WCCard *> *)cards {
    self = [super init];
    if (self) {
        _deckID = [deckID copy];
        _title = [title copy];
        _symbolName = [symbolName copy];
        _mutableCards = [cards mutableCopy];
    }
    return self;
}

+ (NSArray<WCDeck *> *)bundledDecks {
    NSURL *url = [[NSBundle mainBundle] URLForResource:@"Decks" withExtension:@"plist"];
    return url ? [self decksFromPlistAtURL:url] : @[];
}

+ (NSArray<WCDeck *> *)decksFromPlistAtURL:(NSURL *)url {
    NSArray *items = [NSArray arrayWithContentsOfURL:url];
    NSMutableArray<WCDeck *> *decks = [NSMutableArray array];
    for (NSDictionary *item in items) {
        NSMutableArray<WCCard *> *cards = [NSMutableArray array];
        for (NSDictionary *c in item[@"cards"]) {
            [cards addObject:[[WCCard alloc] initWithWord:c[@"word"] meaning:c[@"meaning"] example:c[@"example"]]];
        }
        [decks addObject:[[WCDeck alloc] initWithID:item[@"id"]
                                              title:item[@"title"]
                                         symbolName:item[@"symbol"] ?: @"rectangle.stack"
                                              cards:cards]];
    }
    return [decks copy];
}

- (NSArray<WCCard *> *)cards {
    return [self.mutableCards copy];
}

- (void)addCard:(WCCard *)card {
    [self.mutableCards addObject:card];
}

- (void)removeCard:(WCCard *)card {
    [self.mutableCards removeObject:card];
}

- (NSInteger)countOfCardsInState:(WCCardState)state {
    NSInteger count = 0;
    for (WCCard *card in self.mutableCards) {
        if (card.state == state) {
            count += 1;
        }
    }
    return count;
}

- (double)progress {
    if (self.mutableCards.count == 0) {
        return 0;
    }
    NSInteger total = 0;
    for (WCCard *card in self.mutableCards) {
        total += card.level;
    }
    return (double)total / (double)(self.mutableCards.count * WCCardMaxLevel);
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<WCDeck %@ %lu cards>", self.title, (unsigned long)self.mutableCards.count];
}

#pragma mark - NSSecureCoding

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.deckID forKey:@"id"];
    [coder encodeObject:self.title forKey:@"title"];
    [coder encodeObject:self.symbolName forKey:@"symbol"];
    [coder encodeObject:self.cards forKey:@"cards"];
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSString *deckID = [coder decodeObjectOfClass:[NSString class] forKey:@"id"];
    NSString *title = [coder decodeObjectOfClass:[NSString class] forKey:@"title"];
    NSString *symbol = [coder decodeObjectOfClass:[NSString class] forKey:@"symbol"];
    // 安全解码：说清楚数组里只能是 WCCard
    NSArray<WCCard *> *cards = [coder decodeArrayOfObjectsOfClass:[WCCard class] forKey:@"cards"];
    if (deckID.length == 0 || title.length == 0 || cards == nil) {
        return nil;
    }
    return [self initWithID:deckID title:title symbolName:symbol ?: @"rectangle.stack" cards:cards];
}

@end
