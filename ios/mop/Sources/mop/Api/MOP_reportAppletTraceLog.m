//
//  MOP_reportAppletTraceLog.m
//  mop
//

#import "MOP_reportAppletTraceLog.h"

@implementation MOP_reportAppletTraceLog

- (void)setupApiWithSuccess:(void (^)(NSDictionary<NSString *,id> * _Nonnull))success
                    failure:(void (^)(id _Nullable))failure
                     cancel:(void (^)(void))cancel {
    if (!self.apiServer.length || !self.appId.length || !self.filePath.length) {
        failure(@"Missing required parameters");
        return;
    }

    [[FATClient sharedClient].appletTraceManager reportAppletTraceLog:self.filePath
                                                            apiServer:self.apiServer
                                                             appletId:self.appId
                                                              success:^{
        success(@{});
    } failure:^(NSString *errorMessage) {
        failure(errorMessage ?: @"Failed to report trace log");
    }];
}

@end
