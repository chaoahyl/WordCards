//
//  WCStudyViewController.m
//  WordCards
//

#import "WCStudyViewController.h"
#import "WCCardView.h"
#import <os/log.h>
#import "WordCards-Swift.h"

@interface WCStudyViewController () <WCCardViewDelegate>
@property (nonatomic, strong) WCStudySession *session;
@property (nonatomic, strong) WCProgressStore *store;
@property (nonatomic, strong) UIProgressView *progressBar;
@property (nonatomic, strong) UILabel *progressLabel;
@property (nonatomic, strong) UIView *cardArea;
@property (nonatomic, strong, nullable) WCCardView *cardView;
@property (nonatomic, strong) UILabel *hintLabel;
@property (nonatomic, strong) UIButton *unknownButton;
@property (nonatomic, strong) UIButton *knownButton;
@end

@implementation WCStudyViewController

- (instancetype)initWithSession:(WCStudySession *)session store:(WCProgressStore *)store {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _session = session;
        _store = store;
        self.title = session.deck.title;
        self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    }
    return self;
}

- (void)dealloc {
    // 学习页关掉后会打出这一行；没打出来，说明有循环引用。
    // 用 os_log：NSLog 里有中文时，系统日志里可能显示成 <private>
    os_log(OS_LOG_DEFAULT, "[WordCards] 学习页已释放");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    self.progressBar = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressLabel = [[UILabel alloc] init];
    self.progressLabel.font = [UIFont monospacedDigitSystemFontOfSize:15 weight:UIFontWeightMedium];
    self.progressLabel.textColor = [UIColor secondaryLabelColor];
    self.progressLabel.textAlignment = NSTextAlignmentCenter;

    self.cardArea = [[UIView alloc] init];

    self.hintLabel = [[UILabel alloc] init];
    self.hintLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    self.hintLabel.textColor = [UIColor secondaryLabelColor];
    self.hintLabel.textAlignment = NSTextAlignmentCenter;

    self.unknownButton = [self answerButtonWithTitle:@"不认识" symbol:@"xmark" color:[UIColor systemRedColor]];
    [self.unknownButton addTarget:self action:@selector(unknownTapped) forControlEvents:UIControlEventTouchUpInside];
    self.knownButton = [self answerButtonWithTitle:@"认识" symbol:@"checkmark" color:[UIColor systemGreenColor]];
    [self.knownButton addTarget:self action:@selector(knownTapped) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *buttons = [[UIStackView alloc] initWithArrangedSubviews:@[self.unknownButton, self.knownButton]];
    buttons.spacing = 16;
    buttons.distribution = UIStackViewDistributionFillEqually;

    for (UIView *view in @[self.progressBar, self.progressLabel, self.cardArea, self.hintLabel, buttons]) {
        view.translatesAutoresizingMaskIntoConstraints = NO;
        [self.view addSubview:view];
    }

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.progressBar.topAnchor constraintEqualToAnchor:safe.topAnchor constant:12],
        [self.progressBar.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [self.progressBar.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [self.progressLabel.topAnchor constraintEqualToAnchor:self.progressBar.bottomAnchor constant:8],
        [self.progressLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.cardArea.topAnchor constraintEqualToAnchor:self.progressLabel.bottomAnchor constant:16],
        [self.cardArea.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [self.cardArea.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [self.hintLabel.topAnchor constraintEqualToAnchor:self.cardArea.bottomAnchor constant:14],
        [self.hintLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [buttons.topAnchor constraintEqualToAnchor:self.hintLabel.bottomAnchor constant:14],
        [buttons.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [buttons.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],
        [buttons.heightAnchor constraintEqualToConstant:50],
        [buttons.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-16],
    ]];

    [self showCurrentCard];
}

- (UIButton *)answerButtonWithTitle:(NSString *)title symbol:(NSString *)symbol color:(UIColor *)color {
    UIButtonConfiguration *config = [UIButtonConfiguration tintedButtonConfiguration];
    config.title = title;
    config.image = [UIImage systemImageNamed:symbol];
    config.imagePadding = 6;
    config.cornerStyle = UIButtonConfigurationCornerStyleCapsule;
    config.baseForegroundColor = color;
    config.baseBackgroundColor = color;
    return [UIButton buttonWithConfiguration:config primaryAction:nil];
}

#pragma mark - 显示卡片

- (void)showCurrentCard {
    NSUInteger total = self.session.cards.count;
    NSUInteger index = MIN(self.session.currentIndex + 1, total);
    self.progressLabel.text = [NSString stringWithFormat:@"%lu / %lu", (unsigned long)index, (unsigned long)total];
    [self.progressBar setProgress:total > 0 ? (float)self.session.currentIndex / (float)total : 0 animated:YES];

    WCCard *card = self.session.currentCard;
    if (card == nil) {
        [self setAnswerButtonsEnabled:NO];
        self.hintLabel.text = @"这一轮学完了";
        [self showResult];
        return;
    }

    WCCardView *cardView = [[WCCardView alloc] initWithCard:card];
    cardView.translatesAutoresizingMaskIntoConstraints = NO;
    cardView.delegate = self;
    // block 被卡片持有，卡片又被学习页持有：block 里直接写 self 就成了循环引用，所以用 weakSelf
    __weak typeof(self) weakSelf = self;
    cardView.flipHandler = ^(BOOL showingBack) {
        weakSelf.hintLabel.text = showingBack ? @"认识往右滑，不认识往左滑" : @"点卡片看意思";
    };
    [self.cardArea addSubview:cardView];
    [NSLayoutConstraint activateConstraints:@[
        [cardView.topAnchor constraintEqualToAnchor:self.cardArea.topAnchor],
        [cardView.bottomAnchor constraintEqualToAnchor:self.cardArea.bottomAnchor],
        [cardView.leadingAnchor constraintEqualToAnchor:self.cardArea.leadingAnchor],
        [cardView.trailingAnchor constraintEqualToAnchor:self.cardArea.trailingAnchor],
    ]];
    self.cardView = cardView;
    self.hintLabel.text = @"点卡片看意思";
    [self setAnswerButtonsEnabled:YES];

    // 新卡片从小一点、透明的样子出现
    cardView.alpha = 0;
    cardView.transform = CGAffineTransformMakeScale(0.9, 0.9);
    [UIView animateWithDuration:0.25 animations:^{
        cardView.alpha = 1;
        cardView.transform = CGAffineTransformIdentity;
    }];
}

- (void)setAnswerButtonsEnabled:(BOOL)enabled {
    self.unknownButton.enabled = enabled;
    self.knownButton.enabled = enabled;
}

- (void)knownTapped {
    [self setAnswerButtonsEnabled:NO];
    [self.cardView flyOutKnown:YES];
}

- (void)unknownTapped {
    [self setAnswerButtonsEnabled:NO];
    [self.cardView flyOutKnown:NO];
}

#pragma mark - WCCardViewDelegate

- (void)cardView:(WCCardView *)cardView didFlyOutKnown:(BOOL)known {
    [self.session answerCurrentCardKnown:known];
    [self.store save];
    [cardView removeFromSuperview];
    self.cardView = nil;
    [self showCurrentCard];
}

#pragma mark - 一轮结束

- (void)showResult {
    NSMutableString *message = [NSMutableString stringWithFormat:@"认识 %ld 个，不认识 %ld 个",
                                (long)self.session.knownCount, (long)self.session.unknownCount];
    NSArray<WCCard *> *missed = self.session.missedCards;
    if (missed.count > 0) {
        NSArray<WCCard *> *firstFew = [missed subarrayWithRange:NSMakeRange(0, MIN(missed.count, (NSUInteger)5))];
        [message appendFormat:@"\n要再看看：%@", [[firstFew valueForKey:@"word"] componentsJoinedByString:@"、"]];
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"这一轮学完了"
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"再来一轮" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [weakSelf startNewRound];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"分享结果" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [weakSelf shareResult];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"返回" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        [weakSelf.navigationController popViewControllerAnimated:YES];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)startNewRound {
    self.session = [[WCStudySession alloc] initWithDeck:self.session.deck];
    [self.progressBar setProgress:0 animated:NO];
    [self showCurrentCard];
}

- (void)shareResult {
    // 分享图是用 Swift 画的（ShareCardRenderer.swift），OC 通过 WordCards-Swift.h 调用
    UIImage *image = [WCShareCardRenderer imageForSession:self.session];
    // 存成 PNG 文件再分享：分享面板顶部会显示文件名和缩略图
    NSString *name = [NSString stringWithFormat:@"单词卡-%@.png", self.session.deck.title];
    NSURL *url = [[NSFileManager defaultManager].temporaryDirectory URLByAppendingPathComponent:name];
    [UIImagePNGRepresentation(image) writeToURL:url atomically:YES];
    UIActivityViewController *share = [[UIActivityViewController alloc] initWithActivityItems:@[url]
                                                                        applicationActivities:nil];
    __weak typeof(self) weakSelf = self;
    share.completionWithItemsHandler = ^(UIActivityType activityType, BOOL completed, NSArray *items, NSError *error) {
        [weakSelf showResult];
    };
    [self presentViewController:share animated:YES completion:nil];
}

@end
