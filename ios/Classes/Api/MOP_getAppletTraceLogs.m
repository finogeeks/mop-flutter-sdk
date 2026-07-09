//
//  MOP_getAppletTraceLogs.m
//  mop
//

#import "MOP_getAppletTraceLogs.h"

@implementation MOP_getAppletTraceLogs

- (void)setupApiWithSuccess:(void (^)(NSDictionary<NSString *,id> * _Nonnull))success
                    failure:(void (^)(id _Nullable))failure
                     cancel:(void (^)(void))cancel {
    if (!self.apiServer.length || !self.appId.length) {
        failure(@"Missing required parameters");
        return;
    }

    NSArray<NSString *> *fileList = [[FATClient sharedClient].appletTraceManager
                                     getAppletTraceLogs:self.apiServer
                                     appletId:self.appId];
    success(@{@"list": fileList ?: @[]});
}

@end
