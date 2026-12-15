//
//  WCCardStyle.m
//  WordCards
//

#import "WCCardStyle.h"

NSString *WCCardStateTitle(WCCardState state) {
    switch (state) {
        case WCCardStateNew: return @"新词";
        case WCCardStateWrong: return @"答错";
        case WCCardStateFamiliar: return @"有印象";
        case WCCardStateKnown: return @"认识";
        case WCCardStateMastered: return @"掌握";
    }
    return @"";
}

UIColor *WCCardStateColor(WCCardState state) {
    switch (state) {
        case WCCardStateNew: return [UIColor systemGrayColor];
        case WCCardStateWrong: return [UIColor systemRedColor];
        case WCCardStateFamiliar: return [UIColor systemOrangeColor];
        case WCCardStateKnown: return [UIColor systemBlueColor];
        case WCCardStateMastered: return [UIColor systemGreenColor];
    }
    return [UIColor systemGrayColor];
}

NSAttributedString *WCCardStateLegend(NSArray<NSNumber *> *counts, UIFont *font) {
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] init];
    for (NSUInteger i = 0; i < counts.count; i++) {
        WCCardState state = (WCCardState)i;
        if (i > 0) {
            [text appendAttributedString:[[NSAttributedString alloc] initWithString:@"   "]];
        }
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:@"● "
            attributes:@{NSForegroundColorAttributeName: WCCardStateColor(state), NSFontAttributeName: font}]];
        NSString *item = [NSString stringWithFormat:@"%@ %@", WCCardStateTitle(state), counts[i]];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:item
            attributes:@{NSForegroundColorAttributeName: [UIColor secondaryLabelColor], NSFontAttributeName: font}]];
    }
    return text;
}
