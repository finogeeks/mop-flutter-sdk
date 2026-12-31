//
//  MOP_reportAppletTraceLog.h
//  mop
//

#import "MOPBaseApi.h"

NS_ASSUME_NONNULL_BEGIN

@interface MOP_reportAppletTraceLog : MOPBaseApi

@property (nonatomic, copy) NSString *apiServer;
@property (nonatomic, copy) NSString *appId;
@property (nonatomic, copy) NSString *filePath;

@end

NS_ASSUME_NONNULL_END
