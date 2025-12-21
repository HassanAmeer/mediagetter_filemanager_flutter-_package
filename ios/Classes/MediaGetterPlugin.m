#import "MediaGetterPlugin.h"
#if __has_include(<mediagetter/mediagetter-Swift.h>)
#import <mediagetter/mediagetter-Swift.h>
#else
// Support project import fallback if the generated compatibility header
// is not copied when this plugin is created as a library.
// https://forums.swift.org/t/swift-static-libraries-dont-copy-generated-objective-c-header/19816
#import "mediagetter-Swift.h"
#endif

@implementation MediaGetterPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftMediaGetterPlugin registerWithRegistrar:registrar];
}
@end
