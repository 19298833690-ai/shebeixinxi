#import "DeviceInfoViewController.h"
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static UIColor *DIAppBlue(void) {
    return [UIColor colorWithRed:0.17 green:0.40 blue:0.96 alpha:1.0];
}
static UIColor *DIAppCyan(void) {
    return [UIColor colorWithRed:0.22 green:0.72 blue:0.98 alpha:1.0];
}
static UIColor *DICardBackground(void) {
    return [UIColor secondarySystemGroupedBackgroundColor];
}

@interface DIGradientView : UIView
@end
@implementation DIGradientView
+ (Class)layerClass { return [CAGradientLayer class]; }
@end

@interface DeviceInfoViewController ()
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIStackView *contentStack;
@property (nonatomic, strong) UIView *toastView;
@property (nonatomic, strong) UILabel *toastLabel;
@property (nonatomic, assign) ATTrackingManagerAuthorizationStatus trackingStatus;
@end

@implementation DeviceInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    DIPrepare();
    self.trackingStatus = [ATTrackingManager trackingAuthorizationStatus];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:self.scrollView];

    [NSLayoutConstraint activateConstraints:@[
        [self.scrollView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];

    self.contentStack = [[UIStackView alloc] initWithArrangedSubviews:@[]];
    self.contentStack.axis = UILayoutConstraintAxisVertical;
    self.contentStack.spacing = 16;
    self.contentStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.scrollView addSubview:self.contentStack];

    [NSLayoutConstraint activateConstraints:@[
        [self.contentStack.topAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.topAnchor constant:8],
        [self.contentStack.bottomAnchor constraintEqualToAnchor:self.scrollView.contentLayoutGuide.bottomAnchor constant:-48],
        [self.contentStack.leadingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.leadingAnchor constant:16],
        [self.contentStack.trailingAnchor constraintEqualToAnchor:self.scrollView.frameLayoutGuide.trailingAnchor constant:-16]
    ]];

    [self buildToast];

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(reloadContent) name:UIApplicationDidBecomeActiveNotification object:nil];
    [nc addObserver:self selector:@selector(reloadContent) name:@"DINetworkChanged" object:nil];
    [nc addObserver:self selector:@selector(reloadContent) name:UIDeviceBatteryLevelDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(reloadContent) name:UIDeviceBatteryStateDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(reloadContent) name:UIScreenBrightnessDidChangeNotification object:nil];

    [self reloadContent];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

// MARK: - 构建界面

- (void)reloadContent {
    for (UIView *v in [self.contentStack.arrangedSubviews copy]) {
        [self.contentStack removeArrangedSubview:v];
        [v removeFromSuperview];
    }
    [self.contentStack addArrangedSubview:[self buildHeaderCard]];
    for (DISection *section in [self buildSections]) {
        [self.contentStack addArrangedSubview:[self buildCardForSection:section]];
    }

    UILabel *footer = [[UILabel alloc] init];
    footer.text = @"未签名 IPA · 使用全能签等工具自签后安装";
    footer.font = [UIFont systemFontOfSize:12];
    footer.textColor = [UIColor secondaryLabelColor];
    footer.textAlignment = NSTextAlignmentCenter;
    footer.numberOfLines = 0;
    [self.contentStack addArrangedSubview:footer];
    [self.contentStack setCustomSpacing:12 afterView:self.contentStack.arrangedSubviews[self.contentStack.arrangedSubviews.count - 2]];
}

- (UIView *)buildHeaderCard {
    DIGradientView *card = [[DIGradientView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.layer.cornerRadius = 24;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.clipsToBounds = YES;
    CAGradientLayer *gradient = (CAGradientLayer *)card.layer;
    gradient.colors = @[(id)DIAppBlue().CGColor, (id)DIAppCyan().CGColor];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(1, 1);

    UIStackView *content = [[UIStackView alloc] init];
    content.axis = UILayoutConstraintAxisVertical;
    content.spacing = 16;
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:content];
    [NSLayoutConstraint activateConstraints:@[
        [content.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [content.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];

    // 顶部行：图标 + 名称/版本 + 刷新按钮
    UIStackView *topRow = [[UIStackView alloc] init];
    topRow.axis = UILayoutConstraintAxisHorizontal;
    topRow.alignment = UIStackViewAlignmentCenter;
    topRow.spacing = 14;

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.18];
    iconWrap.layer.cornerRadius = 16;
    iconWrap.layer.cornerCurve = kCACornerCurveContinuous;
    [iconWrap.widthAnchor constraintEqualToConstant:58].active = YES;
    [iconWrap.heightAnchor constraintEqualToConstant:58].active = YES;

    UIImageView *iconView = [[UIImageView alloc] initWithImage:^{
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:28 weight:UIImageSymbolWeightLight];
        return [UIImage systemImageNamed:([DIDeviceType() isEqualToString:@"iPad"] ? @"ipad" : @"iphone") withConfiguration:cfg];
    }()];
    iconView.tintColor = [UIColor whiteColor];
    iconView.contentMode = UIViewContentModeCenter;
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    [iconWrap addSubview:iconView];
    [NSLayoutConstraint activateConstraints:@[
        [iconView.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [iconView.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor]
    ]];
    [topRow addArrangedSubview:iconWrap];

    UIStackView *textStack = [[UIStackView alloc] init];
    textStack.axis = UILayoutConstraintAxisVertical;
    textStack.spacing = 4;

    UILabel *nameLabel = [[UILabel alloc] init];
    nameLabel.text = DIMarketingName();
    nameLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    nameLabel.textColor = [UIColor whiteColor];
    nameLabel.adjustsFontSizeToFitWidth = YES;
    nameLabel.minimumScaleFactor = 0.6;
    [textStack addArrangedSubview:nameLabel];

    UILabel *subLabel = [[UILabel alloc] init];
    NSString *chip = DIChipName();
    subLabel.text = chip.length > 0 ? [NSString stringWithFormat:@"%@ · %@", DIDeviceSystem(), chip] : DIDeviceSystem();
    subLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    subLabel.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.85];
    subLabel.adjustsFontSizeToFitWidth = YES;
    subLabel.minimumScaleFactor = 0.7;
    [textStack addArrangedSubview:subLabel];
    [topRow addArrangedSubview:textStack];

    UIButton *refreshButton = [UIButton buttonWithType:UIButtonTypeSystem];
    refreshButton.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageSymbolConfiguration *refreshCfg = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
    [refreshButton setImage:[UIImage systemImageNamed:@"arrow.clockwise" withConfiguration:refreshCfg] forState:UIControlStateNormal];
    refreshButton.tintColor = [UIColor whiteColor];
    refreshButton.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.18];
    refreshButton.layer.cornerRadius = 18;
    [refreshButton.widthAnchor constraintEqualToConstant:36].active = YES;
    [refreshButton.heightAnchor constraintEqualToConstant:36].active = YES;
    [refreshButton addTarget:self action:@selector(refreshTapped) forControlEvents:UIControlEventTouchUpInside];
    refreshButton.accessibilityLabel = @"刷新";
    [topRow addArrangedSubview:refreshButton];
    [refreshButton setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [refreshButton setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    [content addArrangedSubview:topRow];

    UIButton *copyAll = [self filledButtonWithTitle:@"复制全部设备信息" symbol:@"doc.on.doc" background:[UIColor whiteColor] foreground:DIAppBlue()];
    [copyAll addTarget:self action:@selector(copyAllTapped) forControlEvents:UIControlEventTouchUpInside];
    [content addArrangedSubview:copyAll];

    return card;
}

- (UIButton *)filledButtonWithTitle:(NSString *)title symbol:(NSString *)symbol background:(UIColor *)background foreground:(UIColor *)foreground {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration *cfg = [UIButtonConfiguration filledButtonConfiguration];
    cfg.title = title;
    cfg.image = [UIImage systemImageNamed:symbol];
    cfg.imagePadding = 6;
    cfg.cornerStyle = UIButtonConfigurationCornerStyleMedium;
    cfg.baseBackgroundColor = background;
    cfg.baseForegroundColor = foreground;
    UIFont *font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    cfg.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey, id> *(NSDictionary<NSAttributedStringKey, id> *attrs) {
        NSMutableDictionary *d = [attrs mutableCopy];
        d[NSFontAttributeName] = font;
        return d;
    };
    button.configuration = cfg;
    [button.heightAnchor constraintEqualToConstant:46].active = YES;
    return button;
}

- (UIView *)paddedView:(UIView *)view top:(CGFloat)top left:(CGFloat)left bottom:(CGFloat)bottom right:(CGFloat)right {
    UIView *wrap = [[UIView alloc] init];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    [wrap addSubview:view];
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:wrap.topAnchor constant:top],
        [view.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:left],
        [view.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor constant:-right],
        [view.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor constant:-bottom]
    ]];
    return wrap;
}

- (UIView *)separator {
    UIView *line = [[UIView alloc] init];
    line.backgroundColor = [UIColor separatorColor];
    line.translatesAutoresizingMaskIntoConstraints = NO;
    [line.heightAnchor constraintEqualToConstant:1.0 / [[UIScreen mainScreen] scale]].active = YES;
    return line;
}

- (UIView *)buildCardForSection:(DISection *)section {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = DICardBackground();
    card.layer.cornerRadius = 18;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.clipsToBounds = YES;

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 0;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor]
    ]];

    // 分组标题
    UIStackView *header = [[UIStackView alloc] init];
    header.axis = UILayoutConstraintAxisHorizontal;
    header.alignment = UIStackViewAlignmentCenter;
    header.spacing = 8;

    UIView *badge = [[UIView alloc] init];
    badge.translatesAutoresizingMaskIntoConstraints = NO;
    badge.backgroundColor = [section.tint colorWithAlphaComponent:0.15];
    badge.layer.cornerRadius = 7;
    badge.layer.cornerCurve = kCACornerCurveContinuous;
    [badge.widthAnchor constraintEqualToConstant:24].active = YES;
    [badge.heightAnchor constraintEqualToConstant:24].active = YES;

    UIImageSymbolConfiguration *iconCfg = [UIImageSymbolConfiguration configurationWithPointSize:11 weight:UIImageSymbolWeightBold];
    UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:section.icon withConfiguration:iconCfg]];
    iconView.tintColor = section.tint;
    iconView.contentMode = UIViewContentModeCenter;
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    [badge addSubview:iconView];
    [NSLayoutConstraint activateConstraints:@[
        [iconView.centerXAnchor constraintEqualToAnchor:badge.centerXAnchor],
        [iconView.centerYAnchor constraintEqualToAnchor:badge.centerYAnchor]
    ]];
    [header addArrangedSubview:badge];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = section.title;
    titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    titleLabel.textColor = [UIColor secondaryLabelColor];
    [header addArrangedSubview:titleLabel];
    [stack addArrangedSubview:[self paddedView:header top:14 left:16 bottom:8 right:16]];

    // 数据行
    NSArray<DIItem *> *items = section.items;
    for (NSUInteger i = 0; i < items.count; i++) {
        [stack addArrangedSubview:[self buildRowForItem:items[i]]];
        if (i + 1 < items.count) {
            [stack addArrangedSubview:[self paddedView:[self separator] top:0 left:16 bottom:0 right:0]];
        }
    }

    if (section.showsTrackingFooter) {
        [stack addArrangedSubview:[self buildTrackingFooter]];
    }

    return card;
}

- (UIView *)buildRowForItem:(DIItem *)item {
    __weak typeof(self) weakSelf = self;

    if (item.mono) {
        UIView *row = [[UIView alloc] init];
        row.userInteractionEnabled = YES;
        UIStackView *stack = [[UIStackView alloc] init];
        stack.axis = UILayoutConstraintAxisVertical;
        stack.spacing = 5;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        [row addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [stack.topAnchor constraintEqualToAnchor:row.topAnchor constant:11],
            [stack.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:16],
            [stack.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-16],
            [stack.bottomAnchor constraintEqualToAnchor:row.bottomAnchor constant:-11]
        ]];

        UIStackView *top = [[UIStackView alloc] init];
        top.axis = UILayoutConstraintAxisHorizontal;
        top.alignment = UIStackViewAlignmentCenter;
        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.text = item.title;
        titleLabel.font = [UIFont systemFontOfSize:13];
        titleLabel.textColor = [UIColor secondaryLabelColor];
        [top addArrangedSubview:titleLabel];
        if (item.copyable) {
            UIImageView *copyIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"doc.on.doc" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightMedium]]];
            copyIcon.tintColor = self.view.tintColor;
            [top addArrangedSubview:copyIcon];
        }
        [stack addArrangedSubview:top];

        UILabel *valueLabel = [[UILabel alloc] init];
        valueLabel.text = item.value;
        valueLabel.font = [UIFont monospacedSystemFontOfSize:15 weight:UIFontWeightSemibold];
        valueLabel.textColor = item.copyable ? [UIColor labelColor] : [UIColor secondaryLabelColor];
        valueLabel.numberOfLines = 1;
        valueLabel.adjustsFontSizeToFitWidth = YES;
        valueLabel.minimumScaleFactor = 0.6;
        [stack addArrangedSubview:valueLabel];

        if (item.copyable) {
            UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(rowTapped:)];
            [row addGestureRecognizer:tap];
            objc_setAssociatedObject(tap, "value", item.value, OBJC_ASSOCIATION_COPY_NONATOMIC);
        }
        return row;
    }

    UIView *row = [[UIView alloc] init];
    row.userInteractionEnabled = YES;
    UIStackView *h = [[UIStackView alloc] init];
    h.axis = UILayoutConstraintAxisHorizontal;
    h.alignment = UIStackViewAlignmentCenter;
    h.spacing = 10;
    h.translatesAutoresizingMaskIntoConstraints = NO;
    [row addSubview:h];
    [NSLayoutConstraint activateConstraints:@[
        [h.topAnchor constraintEqualToAnchor:row.topAnchor constant:13],
        [h.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:16],
        [h.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-16],
        [h.bottomAnchor constraintEqualToAnchor:row.bottomAnchor constant:-13]
    ]];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = item.title;
    titleLabel.font = [UIFont systemFontOfSize:15];
    titleLabel.textColor = [UIColor labelColor];
    [titleLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [titleLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [h addArrangedSubview:titleLabel];

    UILabel *valueLabel = [[UILabel alloc] init];
    valueLabel.text = item.value;
    valueLabel.font = [UIFont systemFontOfSize:15];
    valueLabel.textColor = [UIColor secondaryLabelColor];
    valueLabel.textAlignment = NSTextAlignmentRight;
    valueLabel.numberOfLines = 2;
    [valueLabel setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [h addArrangedSubview:valueLabel];

    if (item.copyable) {
        UIImageView *copyIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"doc.on.doc" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightMedium]]];
        copyIcon.tintColor = self.view.tintColor;
        [copyIcon setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [copyIcon setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [h addArrangedSubview:copyIcon];

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(rowTapped:)];
        [row addGestureRecognizer:tap];
        objc_setAssociatedObject(tap, "value", item.value, OBJC_ASSOCIATION_COPY_NONATOMIC);
    }
    return row;
}

- (UIView *)buildTrackingFooter {
    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 0;
    [stack addArrangedSubview:[self separator]];

    switch (self.trackingStatus) {
        case ATTrackingManagerAuthorizationStatusNotDetermined: {
            UIButton *button = [self filledButtonWithTitle:@"请求 IDFA 授权" symbol:@"hand.tap.fill" background:DIAppBlue() foreground:[UIColor whiteColor]];
            [button addTarget:self action:@selector(requestTrackingTapped) forControlEvents:UIControlEventTouchUpInside];
            [stack addArrangedSubview:[self paddedView:button top:14 left:14 bottom:14 right:14]];
            break;
        }
        case ATTrackingManagerAuthorizationStatusDenied:
        case ATTrackingManagerAuthorizationStatusRestricted: {
            UIButton *button = [self filledButtonWithTitle:@"前往系统设置开启追踪权限" symbol:@"gear" background:[DIAppBlue() colorWithAlphaComponent:0.12] foreground:DIAppBlue()];
            [button addTarget:self action:@selector(openSettingsTapped) forControlEvents:UIControlEventTouchUpInside];
            [stack addArrangedSubview:[self paddedView:button top:14 left:14 bottom:14 right:14]];
            break;
        }
        case ATTrackingManagerAuthorizationStatusAuthorized: {
            UIStackView *row = [[UIStackView alloc] init];
            row.axis = UILayoutConstraintAxisHorizontal;
            row.alignment = UIStackViewAlignmentCenter;
            row.spacing = 6;
            UIImageView *check = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"checkmark.seal.fill" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightMedium]]];
            check.tintColor = [UIColor systemGreenColor];
            [row addArrangedSubview:check];
            UILabel *label = [[UILabel alloc] init];
            label.text = @"已授权，IDFA 为真实广告标识";
            label.font = [UIFont systemFontOfSize:13];
            label.textColor = [UIColor secondaryLabelColor];
            [row addArrangedSubview:label];
            [stack addArrangedSubview:[self paddedView:row top:12 left:16 bottom:12 right:16]];
            break;
        }
    }
    return stack;
}

// MARK: - 数据

- (NSArray<DISection *> *)buildSections {
    NSMutableArray<DISection *> *result = [NSMutableArray array];

    // 广告与追踪标识
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"广告与追踪标识";
        s.icon = @"megaphone.fill";
        s.tint = [UIColor systemOrangeColor];
        s.showsTrackingFooter = YES;
        BOOL authorized = (self.trackingStatus == ATTrackingManagerAuthorizationStatusAuthorized);
        s.items = @[
            [DIItem title:@"IDFA · 广告标识符" value:(authorized ? DIIDFA() : @"未授权") mono:YES copyable:authorized],
            [DIItem title:@"追踪授权状态" value:DITrackingStatusText() mono:NO copyable:NO],
            [DIItem title:@"IDFV · 供应商标识" value:DIIDFV() mono:YES copyable:YES]
        ];
        [result addObject:s];
    }

    // 设备
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"设备";
        s.icon = @"iphone";
        s.tint = [UIColor systemBlueColor];
        NSMutableArray<DIItem *> *items = [NSMutableArray arrayWithArray:@[
            [DIItem title:@"设备名称" value:[[UIDevice currentDevice] name]],
            [DIItem title:@"设备类型" value:DIDeviceType() mono:NO copyable:NO],
            [DIItem title:@"设备型号" value:DIMarketingName() mono:NO copyable:NO],
            [DIItem title:@"型号标识" value:DIModelIdentifier()]
        ]];
        if (DIChipName().length > 0) {
            [items addObject:[DIItem title:@"芯片" value:DIChipName() mono:NO copyable:NO]];
        }
        s.items = items;
        [result addObject:s];
    }

    // 屏幕
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"屏幕";
        s.icon = @"display";
        s.tint = [UIColor systemPurpleColor];
        s.items = @[
            [DIItem title:@"物理分辨率" value:DIScreenResolution() mono:NO copyable:NO],
            [DIItem title:@"逻辑分辨率" value:DIScreenLogical() mono:NO copyable:NO],
            [DIItem title:@"最高刷新率" value:DIScreenRefreshRate() mono:NO copyable:NO],
            [DIItem title:@"屏幕亮度" value:DIScreenBrightness() mono:NO copyable:NO]
        ];
        [result addObject:s];
    }

    // 硬件与电池
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"硬件与电池";
        s.icon = @"cpu";
        s.tint = [UIColor systemGreenColor];
        s.items = @[
            [DIItem title:@"电池电量" value:DIBatteryLevel() mono:NO copyable:NO],
            [DIItem title:@"电池状态" value:DIBatteryState() mono:NO copyable:NO],
            [DIItem title:@"低电量模式" value:DILowPowerMode() mono:NO copyable:NO],
            [DIItem title:@"CPU 核心数" value:DICPUCount() mono:NO copyable:NO],
            [DIItem title:@"CPU 架构" value:DICPUArch() mono:NO copyable:NO],
            [DIItem title:@"物理内存" value:DIMemory() mono:NO copyable:NO],
            [DIItem title:@"存储总容量" value:DIStorageTotal() mono:NO copyable:NO],
            [DIItem title:@"可用存储" value:DIStorageFree() mono:NO copyable:NO]
        ];
        [result addObject:s];
    }

    // 网络
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"网络";
        s.icon = @"wifi";
        s.tint = [UIColor systemCyanColor];
        s.items = @[
            [DIItem title:@"网络类型" value:DINetworkText() mono:NO copyable:NO],
            [DIItem title:@"Wi-Fi 地址" value:DIWiFiIP() mono:YES copyable:YES],
            [DIItem title:@"蜂窝网络地址" value:DICellularIP() mono:YES copyable:YES]
        ];
        [result addObject:s];
    }

    // 系统
    {
        DISection *s = [[DISection alloc] init];
        s.title = @"系统";
        s.icon = @"gearshape.fill";
        s.tint = [UIColor systemGrayColor];
        s.items = @[
            [DIItem title:@"系统版本" value:DIDeviceSystem()],
            [DIItem title:@"系统语言" value:DIPreferredLanguage()],
            [DIItem title:@"国家/地区" value:DIRegionCode() mono:NO copyable:NO],
            [DIItem title:@"时区" value:DITimeZoneText()],
            [DIItem title:@"已运行时间" value:DIUptime() mono:NO copyable:NO]
        ];
        [result addObject:s];
    }

    return result;
}

// MARK: - 轻提示

- (void)buildToast {
    self.toastView = [[UIView alloc] init];
    self.toastView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.82];
    self.toastView.layer.cornerRadius = 18;
    self.toastView.alpha = 0;
    self.toastView.translatesAutoresizingMaskIntoConstraints = NO;
    self.toastView.userInteractionEnabled = NO;
    [self.view addSubview:self.toastView];

    self.toastLabel = [[UILabel alloc] init];
    self.toastLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.toastLabel.textColor = [UIColor whiteColor];
    self.toastLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.toastView addSubview:self.toastLabel];

    [NSLayoutConstraint activateConstraints:@[
        [self.toastLabel.topAnchor constraintEqualToAnchor:self.toastView.topAnchor constant:10],
        [self.toastLabel.bottomAnchor constraintEqualToAnchor:self.toastView.bottomAnchor constant:-10],
        [self.toastLabel.leadingAnchor constraintEqualToAnchor:self.toastView.leadingAnchor constant:18],
        [self.toastLabel.trailingAnchor constraintEqualToAnchor:self.toastView.trailingAnchor constant:-18],
        [self.toastView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.toastView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-24]
    ]];
}

- (void)showToast:(NSString *)text {
    self.toastLabel.text = text;
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(hideToast) object:nil];
    [UIView animateWithDuration:0.2 animations:^{
        self.toastView.alpha = 1;
    }];
    [self performSelector:@selector(hideToast) withObject:nil afterDelay:1.6];
}

- (void)hideToast {
    [UIView animateWithDuration:0.25 animations:^{
        self.toastView.alpha = 0;
    }];
}

// MARK: - 操作

- (void)rowTapped:(UITapGestureRecognizer *)tap {
    NSString *value = objc_getAssociatedObject(tap, "value");
    if (value.length == 0) return;
    [UIPasteboard generalPasteboard].string = value;
    UIImpactFeedbackGenerator *feedback = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback impactOccurred];
    [self showToast:@"已复制"];
}

- (void)copyAllTapped {
    NSMutableArray<NSString *> *blocks = [NSMutableArray array];
    for (DISection *section in [self buildSections]) {
        NSMutableArray<NSString *> *lines = [NSMutableArray array];
        [lines addObject:[NSString stringWithFormat:@"【%@】", section.title]];
        for (DIItem *item in section.items) {
            [lines addObject:[NSString stringWithFormat:@"%@：%@", item.title, item.value]];
        }
        [blocks addObject:[lines componentsJoinedByString:@"\n"]];
    }
    [UIPasteboard generalPasteboard].string = [blocks componentsJoinedByString:@"\n\n"];
    UIImpactFeedbackGenerator *feedback = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback impactOccurred];
    [self showToast:@"已复制全部信息"];
}

- (void)refreshTapped {
    self.trackingStatus = [ATTrackingManager trackingAuthorizationStatus];
    [self reloadContent];
    UIImpactFeedbackGenerator *feedback = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback impactOccurred];
    [self showToast:@"已刷新"];
}

- (void)requestTrackingTapped {
    __weak typeof(self) weakSelf = self;
    [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
        dispatch_async(dispatch_get_main_queue(), ^{
            DeviceInfoViewController *strongSelf = weakSelf;
            if (!strongSelf) return;
            strongSelf.trackingStatus = status;
            [strongSelf reloadContent];
            [strongSelf showToast:(status == ATTrackingManagerAuthorizationStatusAuthorized ? @"已获取 IDFA" : @"未获得授权")];
        });
    }];
}

- (void)openSettingsTapped {
    NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    if (url && [[UIApplication sharedApplication] canOpenURL:url]) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

@end
