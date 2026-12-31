//
//  MOPTraceDelegate.m
//  mop
//

#import "MOPTraceDelegate.h"
#import "MopPlugin.h"

@implementation MOPTraceDelegate

+ (instancetype)instance {
    static MOPTraceDelegate *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[MOPTraceDelegate alloc] init];
    });
    return instance;
}

- (void)requestUserAuthorization:(void (^)(BOOL enableTrace))completion {
    FlutterMethodChannel *channel = [MopPlugin instance].methodChannel;
    if (!channel) {
        completion(NO);
        return;
    }

    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    FATAppletInfo *currentApplet = [[FATClient sharedClient] currentApplet];
    if (currentApplet.appId.length > 0) {
        params[@"appId"] = currentApplet.appId;
    }
    if (currentApplet.apiServer.length > 0) {
        params[@"apiServer"] = currentApplet.apiServer;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        [channel invokeMethod:@"extensionApi:requestTraceAuthorization"
                    arguments:params
                       result:^(id _Nullable result) {
            if ([result isKindOfClass:[NSDictionary class]]) {
                id allowed = ((NSDictionary *)result)[@"allowed"];
                if ([allowed isKindOfClass:[NSNumber class]]) {
                    completion([allowed boolValue]);
                    return;
                }
            }
            completion(NO);
        }];
    });
}

@end
