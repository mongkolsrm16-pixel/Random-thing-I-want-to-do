#import "UE2Bridge.h"
#include "ue2_loader.hpp"

@implementation UE2PackageBridge

+ (NSDictionary<NSString *, id> *)inspectPackageAtPath:(NSString *)path
                                              maxNames:(NSInteger)maxNames {
    const char *cPath = path.fileSystemRepresentation;
    UE2PackageSummary summary = ue2_parse_package(cPath, static_cast<int32_t>(maxNames));

    NSMutableArray<NSString *> *names = [NSMutableArray arrayWithCapacity:summary.names.size()];
    for (const std::string &item : summary.names) {
        NSString *nsItem = [NSString stringWithUTF8String:item.c_str()];
        if (nsItem) {
            [names addObject:nsItem];
        }
    }

    return @{
        @"signature": @(summary.signature),
        @"packageVersion": @(summary.package_version),
        @"licenseeVersion": @(summary.licensee_version),
        @"packageFlags": @(summary.package_flags),
        @"nameCount": @(summary.name_count),
        @"nameOffset": @(summary.name_offset),
        @"exportCount": @(summary.export_count),
        @"exportOffset": @(summary.export_offset),
        @"importCount": @(summary.import_count),
        @"importOffset": @(summary.import_offset),
        @"names": names,
        @"error": [NSString stringWithUTF8String:summary.error.c_str()] ?: @""
    };
}

@end
