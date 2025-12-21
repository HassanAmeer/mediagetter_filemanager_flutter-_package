#import "MediaGetterPlugin.h"
#if __has_include(<media_getter/media_getter-Swift.h>)
#import <media_getter/media_getter-Swift.h>
#else
// Support project import fallback if the generated compatibility header
// is not copied when this plugin is created as a library.
// https://forums.swift.org/t/swift-static-libraries-dont-copy-generated-objective-c-header/19816
#import "media_getter-Swift.h"
#endif

@implementation MediaGetterPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftMediaGetterPlugin registerWithRegistrar:registrar];
}
@end
