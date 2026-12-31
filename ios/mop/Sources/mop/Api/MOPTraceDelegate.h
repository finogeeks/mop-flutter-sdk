//
//  MOPTraceDelegate.h
//  mop
//

#import <Foundation/Foundation.h>
#import <FinApplet/FinApplet.h>

NS_ASSUME_NONNULL_BEGIN

@interface MOPTraceDelegate : NSObject <FATAppletTraceDelegate>

+ (instancetype)instance;

@end

NS_ASSUME_NONNULL_END
