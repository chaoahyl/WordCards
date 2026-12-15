//
//  WCDeckListViewController.m
//  WordCards
//

#import "WCDeckListViewController.h"
#import "WCDeckViewController.h"
#import "WCProgressRingView.h"

static NSString * const WCDeckCellID = @"DeckCell";

@interface WCDeckListViewController ()
@property (nonatomic, strong) WCProgressStore *store;
@end

@implementation WCDeckListViewController

- (instancetype)initWithStore:(WCProgressStore *)store {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _store = store;
        self.title = @"单词卡";
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:WCDeckCellID];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // 从学习页回来，进度变了
    [self.tableView reloadData];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.store.decks.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WCDeck *deck = self.store.decks[(NSUInteger)indexPath.row];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:WCDeckCellID forIndexPath:indexPath];

    UIListContentConfiguration *content = [UIListContentConfiguration subtitleCellConfiguration];
    content.image = [UIImage systemImageNamed:deck.symbolName];
    content.text = deck.title;
    content.textProperties.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    content.secondaryText = [NSString stringWithFormat:@"%lu 个词 · 掌握 %ld 个",
                             (unsigned long)deck.cards.count,
                             (long)[deck countOfCardsInState:WCCardStateMastered]];
    content.secondaryTextProperties.color = [UIColor secondaryLabelColor];
    content.textToSecondaryTextVerticalPadding = 4;
    content.directionalLayoutMargins = NSDirectionalEdgeInsetsMake(14, 0, 14, 0);
    cell.contentConfiguration = content;

    WCProgressRingView *ring = (WCProgressRingView *)cell.accessoryView;
    if (![ring isKindOfClass:[WCProgressRingView class]]) {
        ring = [[WCProgressRingView alloc] initWithFrame:CGRectMake(0, 0, 40, 40)];
        cell.accessoryView = ring;
    }
    ring.progress = deck.progress;
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"点开一组开始背。学习进度只保存在这台手机上。";
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    WCDeck *deck = self.store.decks[(NSUInteger)indexPath.row];
    WCDeckViewController *deckVC = [[WCDeckViewController alloc] initWithDeck:deck store:self.store];
    [self.navigationController pushViewController:deckVC animated:YES];
}

@end
