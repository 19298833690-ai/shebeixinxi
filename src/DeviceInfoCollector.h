#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

@interface DIItem : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *value;
@property (nonatomic, assign) BOOL mono;
@property (nonatomic, assign) BOOL copyable;
+ (instancetype)title:(NSString *)title value:(NSString *)value mono:(BOOL)mono copyable:(BOOL)copyable;
+ (instancetype)title:(NSString *)title value:(NSString *)value;
@end

@interface DISection : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *icon;
@property (nonatomic, strong) UIColor *tint;
@property (nonatomic, strong) NSArray<DIItem *> *items;
@property (nonatomic, assign) BOOL showsTrackingFooter;
@end

void DIPrepare(void);

NSString *DIModelIdentifier(void);
NSString *DIMarketingName(void);
NSString *DIChipName(void);
NSString *DIDeviceType(void);
NSString *DIDeviceSystem(void);

NSString *DIIDFV(void);
NSString *DIIDFA(void);
NSString *DITrackingStatusText(void);

NSString *DIScreenResolution(void);
NSString *DIScreenLogical(void);
NSString *DIScreenRefreshRate(void);
NSString *DIScreenBrightness(void);

NSString *DIBatteryLevel(void);
NSString *DIBatteryState(void);
NSString *DILowPowerMode(void);
NSString *DICPUCount(void);
NSString *DICPUArch(void);
NSString *DIMemory(void);
NSString *DIStorageTotal(void);
NSString *DIStorageFree(void);

NSString *DINetworkText(void);
NSString *DIWiFiIP(void);
NSString *DICellularIP(void);

NSString *DIPreferredLanguage(void);
NSString *DIRegionCode(void);
NSString *DITimeZoneText(void);
NSString *DIUptime(void);