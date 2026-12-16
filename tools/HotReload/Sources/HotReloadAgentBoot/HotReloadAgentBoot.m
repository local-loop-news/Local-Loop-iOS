// Starts the hot reload shim as soon as the injected dylib is loaded.
// InjectionLite boots itself from its own +load in the same image.
#import <Foundation/Foundation.h>

extern void hotreload_agent_start(void);

@interface HotReloadAgentBoot : NSObject
@end

@implementation HotReloadAgentBoot
+ (void)load {
    hotreload_agent_start();
}
@end
