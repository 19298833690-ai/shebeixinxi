#import "DeviceInfoCollector.h"
#import <AdSupport/AdSupport.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <Network/Network.h>
#import <sys/utsname.h>
#import <ifaddrs.h>
#import <arpa/inet.h>
#import <net/if.h>
#import <netdb.h>
#import <sys/sysctl.h>

@implementation DIItem
+ (instancetype)title:(NSString *)title value:(NSString *)value mono:(BOOL)mono copyable:(BOOL)copyable {
    DIItem *item = [[DIItem alloc] init];
    item.title = title;
    item.value = (value.length > 0) ? value : @"未知";
    item.mono = mono;
    item.copyable = copyable;
    return item;
}
+ (instancetype)title:(NSString *)title value:(NSString *)value {
    return [self title:title value:value mono:NO copyable:YES];
}
@end

@implementation DISection
@end

static NSString *gNetworkText = @"检测中…";
static BOOL gNetworkConstrained = NO;

void DIPrepare(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        nw_path_monitor_t monitor = nw_path_monitor_create();
        nw_path_monitor_set_queue(monitor, dispatch_get_main_queue());
        nw_path_monitor_set_update_handler(monitor, ^(nw_path_t path) {
            nw_path_status_t status = nw_path_get_status(path);
            NSString *text = @"无网络连接";
            if (status == nw_path_status_satisfied) {
                if (nw_path_uses_interface_type(path, nw_interface_type_wifi)) {
                    text = @"Wi-Fi";
                } else if (nw_path_uses_interface_type(path, nw_interface_type_cellular)) {
                    text = @"蜂窝移动网络";
                } else if (nw_path_uses_interface_type(path, nw_interface_type_wired)) {
                    text = @"有线网络";
                } else {
                    text = @"其他网络";
                }
            }
            gNetworkText = text;
            gNetworkConstrained = nw_path_is_constrained(path);
            [[NSNotificationCenter defaultCenter] postNotificationName:@"DINetworkChanged" object:nil];
        });
        nw_path_monitor_start(monitor);
    });
}

// MARK: - 机型

static NSDictionary<NSString *, NSArray<NSString *> *> *DIModelTable(void) {
    static NSDictionary *table;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        table = @{
            // iPhone
            @"iPhone11,2": @[@"iPhone XS", @"A12 Bionic"],
            @"iPhone11,4": @[@"iPhone XS Max", @"A12 Bionic"],
            @"iPhone11,6": @[@"iPhone XS Max", @"A12 Bionic"],
            @"iPhone11,8": @[@"iPhone XR", @"A12 Bionic"],
            @"iPhone12,1": @[@"iPhone 11", @"A13 Bionic"],
            @"iPhone12,3": @[@"iPhone 11 Pro", @"A13 Bionic"],
            @"iPhone12,5": @[@"iPhone 11 Pro Max", @"A13 Bionic"],
            @"iPhone12,8": @[@"iPhone SE (第二代)", @"A13 Bionic"],
            @"iPhone13,1": @[@"iPhone 12 mini", @"A14 Bionic"],
            @"iPhone13,2": @[@"iPhone 12", @"A14 Bionic"],
            @"iPhone13,3": @[@"iPhone 12 Pro", @"A14 Bionic"],
            @"iPhone13,4": @[@"iPhone 12 Pro Max", @"A14 Bionic"],
            @"iPhone14,2": @[@"iPhone 13 Pro", @"A15 Bionic"],
            @"iPhone14,3": @[@"iPhone 13 Pro Max", @"A15 Bionic"],
            @"iPhone14,4": @[@"iPhone 13 mini", @"A15 Bionic"],
            @"iPhone14,5": @[@"iPhone 13", @"A15 Bionic"],
            @"iPhone14,6": @[@"iPhone SE (第三代)", @"A15 Bionic"],
            @"iPhone14,7": @[@"iPhone 14", @"A15 Bionic"],
            @"iPhone14,8": @[@"iPhone 14 Plus", @"A15 Bionic"],
            @"iPhone15,2": @[@"iPhone 14 Pro", @"A16 Bionic"],
            @"iPhone15,3": @[@"iPhone 14 Pro Max", @"A16 Bionic"],
            @"iPhone15,4": @[@"iPhone 15", @"A16 Bionic"],
            @"iPhone15,5": @[@"iPhone 15 Plus", @"A16 Bionic"],
            @"iPhone16,1": @[@"iPhone 15 Pro", @"A17 Pro"],
            @"iPhone16,2": @[@"iPhone 15 Pro Max", @"A17 Pro"],
            @"iPhone17,1": @[@"iPhone 16 Pro", @"A18 Pro"],
            @"iPhone17,2": @[@"iPhone 16 Pro Max", @"A18 Pro"],
            @"iPhone17,3": @[@"iPhone 16", @"A18"],
            @"iPhone17,4": @[@"iPhone 16 Plus", @"A18"],
            @"iPhone17,5": @[@"iPhone 16e", @"A18"],
            @"iPhone18,1": @[@"iPhone 17 Pro", @"A19 Pro"],
            @"iPhone18,2": @[@"iPhone 17 Pro Max", @"A19 Pro"],
            @"iPhone18,3": @[@"iPhone 17", @"A19"],
            @"iPhone18,4": @[@"iPhone Air", @"A19 Pro"],
            // iPad
            @"iPad13,4": @[@"iPad Pro 11 英寸 (M1)", @"M1"],
            @"iPad13,5": @[@"iPad Pro 11 英寸 (M1)", @"M1"],
            @"iPad13,6": @[@"iPad Pro 11 英寸 (M1)", @"M1"],
            @"iPad13,7": @[@"iPad Pro 11 英寸 (M1)", @"M1"],
            @"iPad13,8": @[@"iPad Pro 12.9 英寸 (M1)", @"M1"],
            @"iPad13,9": @[@"iPad Pro 12.9 英寸 (M1)", @"M1"],
            @"iPad13,10": @[@"iPad Pro 12.9 英寸 (M1)", @"M1"],
            @"iPad13,11": @[@"iPad Pro 12.9 英寸 (M1)", @"M1"],
            @"iPad13,18": @[@"iPad (第 10 代)", @"A14"],
            @"iPad13,19": @[@"iPad (第 10 代)", @"A14"],
            @"iPad14,1": @[@"iPad mini (第 6 代)", @"A15"],
            @"iPad14,2": @[@"iPad mini (第 6 代)", @"A15"],
            @"iPad14,3": @[@"iPad Pro 11 英寸 (M2)", @"M2"],
            @"iPad14,4": @[@"iPad Pro 11 英寸 (M2)", @"M2"],
            @"iPad14,5": @[@"iPad Pro 12.9 英寸 (M2)", @"M2"],
            @"iPad14,6": @[@"iPad Pro 12.9 英寸 (M2)", @"M2"],
            @"iPad14,8": @[@"iPad Air 11 英寸 (M2)", @"M2"],
            @"iPad14,9": @[@"iPad Air 11 英寸 (M2)", @"M2"],
            @"iPad14,10": @[@"iPad Air 13 英寸 (M2)", @"M2"],
            @"iPad14,11": @[@"iPad Air 13 英寸 (M2)", @"M2"],
            @"iPad15,3": @[@"iPad Air 11 英寸 (M3)", @"M3"],
            @"iPad15,4": @[@"iPad Air 11 英寸 (M3)", @"M3"],
            @"iPad15,5": @[@"iPad Air 13 英寸 (M3)", @"M3"],
            @"iPad15,6": @[@"iPad Air 13 英寸 (M3)", @"M3"],
            @"iPad15,7": @[@"iPad (A16)", @"A16"],
            @"iPad15,8": @[@"iPad (A16)", @"A16"],
            @"iPad16,1": @[@"iPad mini (A17 Pro)", @"A17 Pro"],
            @"iPad16,2": @[@"iPad mini (A17 Pro)", @"A17 Pro"],
            @"iPad16,3": @[@"iPad Pro 11 英寸 (M4)", @"M4"],
            @"iPad16,4": @[@"iPad Pro 11 英寸 (M4)", @"M4"],
            @"iPad16,5": @[@"iPad Pro 13 英寸 (M4)", @"M4"],
            @"iPad16,6": @[@"iPad Pro 13 英寸 (M4)", @"M4"]
        };
    });
    return table;
}

NSString *DIModelIdentifier(void) {
    struct utsname info;
    uname(&info);
    return [NSString stringWithCString:info.machine encoding:NSUTF8StringEncoding] ?: @"";
}

NSString *DIMarketingName(void) {
    NSString *identifier = DIModelIdentifier();
    NSArray *entry = DIModelTable()[identifier];
    return entry.count > 0 ? entry[0] : identifier;
}

NSString *DIChipName(void) {
    NSArray *entry = DIModelTable()[DIModelIdentifier()];
    return entry.count > 1 ? entry[1] : @"";
}

NSString *DIDeviceType(void) {
    switch ([UIDevice currentDevice].userInterfaceIdiom) {
        case UIUserInterfaceIdiomPhone: return @"iPhone";
        case UIUserInterfaceIdiomPad: return @"iPad";
        case UIUserInterfaceIdiomMac: return @"Mac";
        case UIUserInterfaceIdiomTV: return @"Apple TV";
        case UIUserInterfaceIdiomCarPlay: return @"CarPlay";
        default: return @"未知";
    }
}

NSString *DIDeviceSystem(void) {
    UIDevice *d = [UIDevice currentDevice];
    return [NSString stringWithFormat:@"%@ %@", d.systemName, d.systemVersion];
}

// MARK: - 标识符

NSString *DIIDFV(void) {
    return [[[UIDevice currentDevice] identifierForVendor] UUIDString] ?: @"未知";
}

NSString *DIIDFA(void) {
    return [[[ASIdentifierManager sharedManager] advertisingIdentifier] UUIDString];
}

NSString *DITrackingStatusText(void) {
    switch ([ATTrackingManager trackingAuthorizationStatus]) {
        case ATTrackingManagerAuthorizationStatusAuthorized: return @"已授权";
        case ATTrackingManagerAuthorizationStatusDenied: return @"已拒绝";
        case ATTrackingManagerAuthorizationStatusRestricted: return @"受限制";
        case ATTrackingManagerAuthorizationStatusNotDetermined: return @"未请求";
    }
    return @"未知";
}

// MARK: - 屏幕

NSString *DIScreenResolution(void) {
    CGRect bounds = [[UIScreen mainScreen] nativeBounds];
    return [NSString stringWithFormat:@"%.0f × %.0f px", bounds.size.width, bounds.size.height];
}

NSString *DIScreenLogical(void) {
    CGRect bounds = [[UIScreen mainScreen] bounds];
    CGFloat scale = [[UIScreen mainScreen] scale];
    return [NSString stringWithFormat:@"%.0f × %.0f pt (@%.0fx)", bounds.size.width, bounds.size.height, scale];
}

NSString *DIScreenRefreshRate(void) {
    return [NSString stringWithFormat:@"%ld Hz", (long)[[UIScreen mainScreen] maximumFramesPerSecond]];
}

NSString *DIScreenBrightness(void) {
    return [NSString stringWithFormat:@"%.0f%%", [[UIScreen mainScreen] brightness] * 100];
}

// MARK: - 电池与硬件

NSString *DIBatteryLevel(void) {
    float level = [[UIDevice currentDevice] batteryLevel];
    if (level < 0) return @"未知";
    return [NSString stringWithFormat:@"%.0f%%", level * 100];
}

NSString *DIBatteryState(void) {
    switch ([[UIDevice currentDevice] batteryState]) {
        case UIDeviceBatteryStateCharging: return @"充电中";
        case UIDeviceBatteryStateFull: return @"已充满";
        case UIDeviceBatteryStateUnplugged: return @"使用电池";
        default: return @"未知";
    }
}

NSString *DILowPowerMode(void) {
    return [[NSProcessInfo processInfo] isLowPowerModeEnabled] ? @"已开启" : @"未开启";
}

NSString *DICPUCount(void) {
    return [NSString stringWithFormat:@"%lu 核", (unsigned long)[[NSProcessInfo processInfo] processorCount]];
}

NSString *DICPUArch(void) {
#if defined(__arm64__)
    return @"arm64";
#else
    return @"x86_64";
#endif
}

static NSString *DIBytes(int64_t count) {
    if (count <= 0) return @"未知";
    return [NSByteCountFormatter stringFromByteCount:count countStyle:NSByteCountFormatterCountStyleDecimal];
}

NSString *DIMemory(void) {
    return DIBytes((int64_t)[[NSProcessInfo processInfo] physicalMemory]);
}

static NSDictionary *DIStorageValues(void) {
    NSURL *url = [NSURL fileURLWithPath:NSHomeDirectory()];
    return [url resourceValuesForKeys:@[NSURLVolumeTotalCapacityKey, NSURLVolumeAvailableCapacityForImportantUsageKey] error:nil];
}

NSString *DIStorageTotal(void) {
    NSNumber *total = DIStorageValues()[NSURLVolumeTotalCapacityKey];
    return DIBytes([total longLongValue]);
}

NSString *DIStorageFree(void) {
    NSNumber *free = DIStorageValues()[NSURLVolumeAvailableCapacityForImportantUsageKey];
    return DIBytes([free longLongValue]);
}

// MARK: - 网络

static NSString *DIIPv4Address(const char *target) {
    struct ifaddrs *first = NULL;
    if (getifaddrs(&first) != 0 || first == NULL) return nil;
    NSString *result = nil;
    for (struct ifaddrs *p = first; p != NULL; p = p->ifa_next) {
        if (p->ifa_addr == NULL || p->ifa_addr->sa_family != AF_INET) continue;
        if (strcmp(p->ifa_name, target) != 0) continue;
        char host[NI_MAXHOST] = {0};
        if (getnameinfo(p->ifa_addr, sizeof(struct sockaddr_in), host, sizeof(host), NULL, 0, NI_NUMERICHOST) == 0) {
            result = [NSString stringWithCString:host encoding:NSUTF8StringEncoding];
        }
    }
    freeifaddrs(first);
    return result;
}

NSString *DINetworkText(void) {
    return gNetworkConstrained ? [gNetworkText stringByAppendingString:@"（低数据模式）"] : gNetworkText;
}

NSString *DIWiFiIP(void) {
    return DIIPv4Address("en0") ?: @"未连接";
}

NSString *DICellularIP(void) {
    return DIIPv4Address("pdp_ip0") ?: @"未连接";
}

// MARK: - 系统环境

NSString *DIPreferredLanguage(void) {
    return [[NSLocale preferredLanguages] firstObject] ?: @"未知";
}

NSString *DIRegionCode(void) {
    return [[NSLocale currentLocale] objectForKey:NSLocaleCountryCode] ?: @"未知";
}

NSString *DITimeZoneText(void) {
    NSTimeZone *tz = [NSTimeZone localTimeZone];
    NSInteger seconds = [tz secondsFromGMT];
    NSInteger hours = seconds / 3600;
    NSInteger minutes = labs(seconds / 60) % 60;
    return [NSString stringWithFormat:@"%@（GMT%@%02ld:%02ld）", tz.name, hours >= 0 ? @"+" : @"-", (long)labs(hours), (long)minutes];
}

NSString *DIUptime(void) {
    long long total = (long long)[[NSProcessInfo processInfo] systemUptime];
    long long days = total / 86400;
    long long hours = (total % 86400) / 3600;
    long long minutes = (total % 3600) / 60;
    if (days > 0) return [NSString stringWithFormat:@"%lld 天 %lld 小时 %lld 分钟", days, hours, minutes];
    if (hours > 0) return [NSString stringWithFormat:@"%lld 小时 %lld 分钟", hours, minutes];
    return [NSString stringWithFormat:@"%lld 分钟", minutes];
}
