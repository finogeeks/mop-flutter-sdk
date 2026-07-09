//
//  MOP_deleteAppletTraceLogFile.m
//  mop
//

#import "MOP_deleteAppletTraceLogFile.h"

@implementation MOP_deleteAppletTraceLogFile

- (void)setupApiWithSuccess:(void (^)(NSDictionary<NSString *,id> * _Nonnull))success
                    failure:(void (^)(id _Nullable))failure
                     cancel:(void (^)(void))cancel {
    if (!self.filePath.length) {
        failure(@"Missing filePath parameter");
        return;
    }
    if (![[NSFileManager defaultManager] fileExistsAtPath:self.filePath]) {
        failure(@"Trace log file does not exist");
        return;
    }

    [[FATClient sharedClient].appletTraceManager deleteAppletTraceLogFile:self.filePath
                                                                 complete:^{
        success(@{});
    }];
}

@end
