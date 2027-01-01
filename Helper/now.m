#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/message.h>

static NSString *const Info = @"kMRMediaRemoteNowPlayingInfo";
static NSString *lastLine, *lastTitle, *lastCover;
static Class request;
static void (*readInfo)(dispatch_queue_t, void (^)(CFDictionaryRef));
static Boolean (*send)(int, id);
static void (*setElapsed)(double);

static id ask(id target, NSString *name) {
    SEL s = NSSelectorFromString(name);
    return [target respondsToSelector:s] ? ((id (*)(id, SEL))objc_msgSend)(target, s) : nil;
}

static int number(id target, NSString *name) {
    SEL s = NSSelectorFromString(name);
    return [target respondsToSelector:s] ? ((int (*)(id, SEL))objc_msgSend)(target, s) : 0;
}

static BOOL flag(id target, NSString *name) {
    SEL s = NSSelectorFromString(name);
    return [target respondsToSelector:s] ? ((BOOL (*)(id, SEL))objc_msgSend)(target, s) : NO;
}

static void say(NSDictionary *d) {
    NSData *j = [NSJSONSerialization dataWithJSONObject:d options:NSJSONWritingSortedKeys error:nil];
    if (!j) { return; }
    fwrite(j.bytes, 1, j.length, stdout);
    fputc('\n', stdout);
    fflush(stdout);
}

static double finite(id v) {
    double d = [v respondsToSelector:@selector(doubleValue)] ? [v doubleValue] : 0;
    return isfinite(d) && d > 0 ? d : 0;
}

static void look(void) {
    readInfo(dispatch_get_main_queue(), ^(CFDictionaryRef raw) {
        NSDictionary *i = (__bridge NSDictionary *)raw;
        id (^get)(NSString *) = ^id(NSString *k) { return i[[Info stringByAppendingString:k]]; };
        NSString *title = get(@"Title");
        id client = ask(ask(request, @"localNowPlayingPlayerPath"), @"client");
        NSString *parent = ask(client, @"parentApplicationBundleIdentifier"), *app = parent.length ? parent : ask(client, @"bundleIdentifier");
        NSMutableDictionary *out = [NSMutableDictionary dictionary];
        if (title.length && app.length) {
            NSMutableArray *can = [NSMutableArray array];
            for (id c in ask(request, @"localSupportedCommands")) {
                if (flag(c, @"isEnabled")) { [can addObject:@(number(c, @"command"))]; }
            }
            NSDate *at = get(@"Timestamp");
            out[@"title"] = title;
            out[@"app"] = app;
            out[@"artist"] = get(@"Artist") ?: @"";
            out[@"album"] = get(@"Album") ?: @"";
            out[@"duration"] = @(finite(get(@"Duration")));
            out[@"elapsed"] = @(finite(get(@"ElapsedTime")));
            out[@"rate"] = @(finite(get(@"PlaybackRate")));
            out[@"at"] = @([at isKindOfClass:[NSDate class]] ? at.timeIntervalSince1970 : 0);
            out[@"playing"] = @(flag(request, @"localIsPlaying"));
            out[@"can"] = can;
        }
        NSString *line = out.description;
        if (![line isEqualToString:lastLine]) { lastLine = line; say(out); }
        NSString *shown = out[@"title"] ?: @"";
        if (![shown isEqualToString:lastTitle]) { lastTitle = shown; lastCover = nil; }
        NSData *cover = get(@"ArtworkData");
        if (!shown.length || ![cover isKindOfClass:[NSData class]] || !cover.length || cover.length > 12000000) { return; }
        NSString *key = [NSString stringWithFormat:@"%@|%@|%lu|%lu", title, get(@"ArtworkIdentifier"), (unsigned long)cover.length, (unsigned long)cover.hash];
        if ([key isEqualToString:lastCover]) { return; }
        lastCover = key;
        say(@{ @"cover": [cover base64EncodedStringWithOptions:0], @"of": title });
    });
}

static void obey(NSString *word) {
    NSArray<NSString *> *p = [word componentsSeparatedByString:@" "];
    if ([p[0] isEqualToString:@"seek"] && p.count > 1) { setElapsed(p[1].doubleValue); }
    else if ([p[0] isEqualToString:@"do"] && p.count > 1) { send(p[1].intValue, nil); }
    for (NSNumber *wait in @[@0.15, @0.6]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(wait.doubleValue * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ look(); });
    }
}

void moshi_now(void) {
    void *lib = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_NOW);
    request = NSClassFromString(@"MRNowPlayingRequest");
    void (*join)(dispatch_queue_t) = lib ? dlsym(lib, "MRMediaRemoteRegisterForNowPlayingNotifications") : NULL;
    if (lib) {
        readInfo = dlsym(lib, "MRMediaRemoteGetNowPlayingInfo");
        send = dlsym(lib, "MRMediaRemoteSendCommand");
        setElapsed = dlsym(lib, "MRMediaRemoteSetElapsedTime");
    }
    if (!request || !join || !readInfo || !send || !setElapsed) { exit(3); }
    join(dispatch_get_main_queue());
    [[NSNotificationCenter defaultCenter] addObserverForName:nil object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *n) {
        if ([n.name hasPrefix:@"kMRMediaRemote"] || [n.name hasPrefix:@"_kMRMediaRemote"]) {
            static BOOL isWaiting;
            if (isWaiting) { return; }
            isWaiting = YES;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 80 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ isWaiting = NO; look(); });
        }
    }];
    NSMutableData *held = [NSMutableData data];
    dispatch_source_t ear = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_event_handler(ear, ^{
        char b[512];
        ssize_t n = read(0, b, sizeof b);
        if (n <= 0) { exit(0); }
        [held appendBytes:b length:(NSUInteger)n];
        NSString *all = [[NSString alloc] initWithData:held encoding:NSUTF8StringEncoding];
        if (![all hasSuffix:@"\n"]) { return; }
        held.length = 0;
        for (NSString *word in [all componentsSeparatedByString:@"\n"]) {
            if (word.length) { obey(word); }
        }
    });
    dispatch_resume(ear);
    dispatch_source_t beat = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(beat, DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC, 400 * NSEC_PER_MSEC);
    dispatch_source_set_event_handler(beat, ^{ look(); });
    dispatch_resume(beat);
    [[NSRunLoop mainRunLoop] run];
    exit(0);
}
