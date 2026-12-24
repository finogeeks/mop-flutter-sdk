//
//  MOPButtonOpenTypeDelegate.m
//  mop
//
//  Created by vhcan on 2023/6/28.
//

#import "MOPButtonOpenTypeDelegate.h"
#import "MopPlugin.h"
#import "MopCustomMenuModel.h"
#import <mop/MOPTools.h>
#import <objc/runtime.h>

@implementation MOPButtonOpenTypeDelegate

+ (instancetype)instance
{
    static MOPButtonOpenTypeDelegate *_instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        _instance = [[self alloc] init];
    });
    return _instance;
}

- (BOOL)getUserInfoWithAppletInfo:(FATAppletInfo *)appletInfo bindGetUserInfo:(void (^)(NSDictionary *result))bindGetUserInfo
{
    FlutterMethodChannel *channel = [[MopPlugin instance] methodChannel];
    NSLog(@"getUserInfoWithAppletInfo:%@", channel);
    NSString *appId = appletInfo.appId;
    NSDictionary *arguments = appId.length > 0 ? @{@"appId": appId} : nil;
    [channel invokeMethod:@"extensionApi:getUserInfo" arguments:arguments result:^(id _Nullable result) {
        NSDictionary *userInfo;
        if (![result isKindOfClass:[NSDictionary class]]) {
            userInfo = @{@"errMsg":@"getUserInfo:fail return value format invalid"};
        } else {
            userInfo = result;
        }
        bindGetUserInfo(userInfo);
    }];
    return YES;
}

- (BOOL)getUserProfileWithAppletInfo:(FATAppletInfo *)appletInfo
                  bindGetUserProfile:(void (^)(NSDictionary *result))bindGetUserProfile
{
    FlutterMethodChannel *channel = [[MopPlugin instance] methodChannel];
    [channel invokeMethod:@"extensionApi:getUserProfile"
                arguments:nil
                   result:^(id result) {
        if (!bindGetUserProfile) {
            return;
        }
        if ([result isKindOfClass:NSDictionary.class]) {
            bindGetUserProfile(result);
        } else {
            bindGetUserProfile(@{@"fatErrCode": @"fail"});
        }
        
    }];
    return YES;
}

@end
