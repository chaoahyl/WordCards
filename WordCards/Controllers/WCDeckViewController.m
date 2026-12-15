//
//  WCDeckViewController.m
//  WordCards
//

#import "WCDeckViewController.h"
#import "WCStudyViewController.h"
#import "WCStudySession.h"
#import "WCCardCell.h"
#import "WCCardStyle.h"

static CGFloat const WCGridSpacing = 10;
static CGFloat const WCGridInset = 16;
static NSInteger const WCGridColumns = 3;

@interface WCDeckViewController () <UICollectionViewDataSource, UICollectionViewDelegate>
@property (nonatomic, strong) WCDeck *deck;
@property (nonatomic, strong) WCProgressStore *store;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UICollectionViewFlowLayout *layout;
@property (nonatomic, strong) UILabel *legendLabel;
@property (nonatomic, strong) UIButton *studyButton;
@end

@implementation WCDeckViewController

- (instancetype)initWithDeck:(WCDeck *)deck store:(WCProgressStore *)store {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _deck = deck;
        _store = store;
        self.title = deck.title;
        self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd
                                                      target:self
                                                      action:@selector(addCard)];
    self.navigationItem.rightBarButtonItem.accessibilityLabel = @"新建卡片";

    self.layout = [[UICollectionViewFlowLayout alloc] init];
    self.layout.minimumInteritemSpacing = WCGridSpacing;
    self.layout.minimumLineSpacing = WCGridSpacing;
    self.layout.sectionInset = UIEdgeInsetsMake(WCGridInset, WCGridInset, WCGridInset, WCGridInset);

    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:self.layout];
    self.collectionView.translatesAutoresizingMaskIntoConstraints = NO;
    self.collectionView.backgroundColor = [UIColor systemBackgroundColor];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.collectionView registerClass:[WCCardCell class] forCellWithReuseIdentifier:WCCardCell.reuseIdentifier];
    [self.view addSubview:self.collectionView];

    UIView *bar = [self makeBottomBar];
    [self.view addSubview:bar];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [self.collectionView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.collectionView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.collectionView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.collectionView.bottomAnchor constraintEqualToAnchor:bar.topAnchor],
        [bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [bar.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.studyButton.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-12],
    ]];
}

- (UIView *)makeBottomBar {
    UIView *bar = [[UIView alloc] init];
    bar.translatesAutoresizingMaskIntoConstraints = NO;
    bar.backgroundColor = [UIColor secondarySystemBackgroundColor];

    self.legendLabel = [[UILabel alloc] init];
    self.legendLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.legendLabel.textAlignment = NSTextAlignmentCenter;
    self.legendLabel.adjustsFontSizeToFitWidth = YES;
    self.legendLabel.minimumScaleFactor = 0.7;
    [bar addSubview:self.legendLabel];

    UIButtonConfiguration *config = [UIButtonConfiguration filledButtonConfiguration];
    config.cornerStyle = UIButtonConfigurationCornerStyleLarge;
    config.buttonSize = UIButtonConfigurationSizeLarge;
    self.studyButton = [UIButton buttonWithConfiguration:config primaryAction:nil];
    self.studyButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.studyButton addTarget:self action:@selector(startStudy) forControlEvents:UIControlEventTouchUpInside];
    [bar addSubview:self.studyButton];

    [NSLayoutConstraint activateConstraints:@[
        [self.legendLabel.topAnchor constraintEqualToAnchor:bar.topAnchor constant:12],
        [self.legendLabel.leadingAnchor constraintEqualToAnchor:bar.leadingAnchor constant:WCGridInset],
        [self.legendLabel.trailingAnchor constraintEqualToAnchor:bar.trailingAnchor constant:-WCGridInset],
        [self.studyButton.topAnchor constraintEqualToAnchor:self.legendLabel.bottomAnchor constant:12],
        [self.studyButton.leadingAnchor constraintEqualToAnchor:bar.leadingAnchor constant:WCGridInset],
        [self.studyButton.trailingAnchor constraintEqualToAnchor:bar.trailingAnchor constant:-WCGridInset],
    ]];
    return bar;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // 从学习页回来，卡片的颜色要跟着变
    [self.collectionView reloadData];
    [self updateSummary];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat available = CGRectGetWidth(self.collectionView.bounds) - WCGridInset * 2
                        - WCGridSpacing * (WCGridColumns - 1);
    CGFloat width = floor(available / WCGridColumns);
    CGSize size = CGSizeMake(width, round(width * 0.72));
    if (!CGSizeEqualToSize(self.layout.itemSize, size)) {
        self.layout.itemSize = size;
    }
}

- (void)updateSummary {
    NSMutableArray<NSNumber *> *counts = [NSMutableArray array];
    for (NSInteger state = WCCardStateNew; state <= WCCardStateMastered; state++) {
        [counts addObject:@([self.deck countOfCardsInState:(WCCardState)state])];
    }
    self.legendLabel.attributedText = WCCardStateLegend(counts, [UIFont systemFontOfSize:12]);

    NSUInteger count = [WCStudySession studyOrderForCards:self.deck.cards limit:WCStudySessionMaxCards].count;
    UIButtonConfiguration *config = self.studyButton.configuration;
    config.title = count > 0 ? [NSString stringWithFormat:@"开始学习（%lu 张）", (unsigned long)count] : @"还没有卡片";
    self.studyButton.configuration = config;
    self.studyButton.enabled = count > 0;
}

#pragma mark - 学习

- (void)startStudy {
    WCStudySession *session = [[WCStudySession alloc] initWithDeck:self.deck];
    WCStudyViewController *studyVC = [[WCStudyViewController alloc] initWithSession:session store:self.store];
    [self.navigationController pushViewController:studyVC animated:YES];
}

#pragma mark - 新建、编辑、删除

- (void)addCard {
    [self presentEditorForCard:nil];
}

- (void)presentEditorForCard:(nullable WCCard *)card {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:card ? @"编辑卡片" : @"新建卡片"
                                                                   message:@"例句可以不填"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    NSArray<NSString *> *placeholders = @[@"英文单词", @"中文意思", @"例句"];
    NSArray<NSString *> *values = card ? @[card.word, card.meaning, card.example] : @[@"", @"", @""];
    for (NSUInteger i = 0; i < placeholders.count; i++) {
        [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
            field.placeholder = placeholders[i];
            field.text = values[i];
            field.autocapitalizationType = UITextAutocapitalizationTypeNone;
            field.autocorrectionType = UITextAutocorrectionTypeNo;
            field.clearButtonMode = UITextFieldViewModeWhileEditing;
        }];
    }
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];

    __weak typeof(self) weakSelf = self;
    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:@"保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSCharacterSet *spaces = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        NSArray<UITextField *> *fields = weakAlert.textFields;
        NSString *word = [fields[0].text stringByTrimmingCharactersInSet:spaces];
        NSString *meaning = [fields[1].text stringByTrimmingCharactersInSet:spaces];
        NSString *example = [fields[2].text stringByTrimmingCharactersInSet:spaces];
        if (word.length == 0 || meaning.length == 0) {
            return;
        }
        [weakSelf saveCard:card word:word meaning:meaning example:example];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)saveCard:(nullable WCCard *)card word:(NSString *)word meaning:(NSString *)meaning example:(NSString *)example {
    if (card) {
        card.word = word;
        card.meaning = meaning;
        card.example = example;
    } else {
        [self.deck addCard:[[WCCard alloc] initWithWord:word meaning:meaning example:example]];
    }
    [self.store save];
    [self.collectionView reloadData];
    [self updateSummary];
    if (card == nil) {
        NSIndexPath *last = [NSIndexPath indexPathForItem:(NSInteger)self.deck.cards.count - 1 inSection:0];
        [self.collectionView scrollToItemAtIndexPath:last atScrollPosition:UICollectionViewScrollPositionBottom animated:YES];
    }
}

- (void)deleteCard:(WCCard *)card {
    NSUInteger index = [self.deck.cards indexOfObject:card];
    if (index == NSNotFound) {
        return;
    }
    [self.deck removeCard:card];
    [self.store save];
    [self.collectionView deleteItemsAtIndexPaths:@[[NSIndexPath indexPathForItem:(NSInteger)index inSection:0]]];
    [self updateSummary];
}

#pragma mark - UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return (NSInteger)self.deck.cards.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    WCCardCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:WCCardCell.reuseIdentifier
                                                                 forIndexPath:indexPath];
    [cell configureWithCard:self.deck.cards[(NSUInteger)indexPath.item]];
    return cell;
}

#pragma mark - UICollectionViewDelegate

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    WCCardCell *cell = (WCCardCell *)[collectionView cellForItemAtIndexPath:indexPath];
    [cell flip];
}

- (UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView
    contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath
                                         point:(CGPoint)point {
    WCCard *card = self.deck.cards[(NSUInteger)indexPath.item];
    __weak typeof(self) weakSelf = self;
    return [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil
                                                    actionProvider:^UIMenu *(NSArray<UIMenuElement *> *suggested) {
        UIAction *edit = [UIAction actionWithTitle:@"编辑" image:[UIImage systemImageNamed:@"pencil"]
                                        identifier:nil handler:^(UIAction *action) {
            [weakSelf presentEditorForCard:card];
        }];
        UIAction *delete = [UIAction actionWithTitle:@"删除" image:[UIImage systemImageNamed:@"trash"]
                                          identifier:nil handler:^(UIAction *action) {
            [weakSelf deleteCard:card];
        }];
        delete.attributes = UIMenuElementAttributesDestructive;
        return [UIMenu menuWithTitle:card.word children:@[edit, delete]];
    }];
}

@end
