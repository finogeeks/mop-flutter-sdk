//
//  MOP_deleteAllAppletTraceLogFiles.m
//  mop
//

#import "MOP_deleteAllAppletTraceLogFiles.h"

@implementation MOP_deleteAllAppletTraceLogFiles

- (void)setupApiWithSuccess:(void (^)(NSDictionary<NSString *,id> * _Nonnull))success
                    failure:(void (^)(id _Nullable))failure
                     cancel:(void (^)(void))cancel {
    [[FATClient sharedClient].appletTraceManager deleteAllAppletTraceLogFiles:^{
        success(@{});
    }];
}

@end
