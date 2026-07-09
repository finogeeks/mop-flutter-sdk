//
//  MOP_registerTraceAuthorizationHandler.m
//  mop
//

#import "MOP_registerTraceAuthorizationHandler.h"
#import "MOPTraceDelegate.h"

@implementation MOP_registerTraceAuthorizationHandler

- (void)setupApiWithSuccess:(void (^)(NSDictionary<NSString *,id> * _Nonnull))success
                    failure:(void (^)(id _Nullable))failure
                     cancel:(void (^)(void))cancel {
    [FATClient sharedClient].appletTraceDelegate = [MOPTraceDelegate instance];
    success(@{});
}

@end
