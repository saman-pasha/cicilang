/* frameworks.c: the headers of the framework directories that -F and -iframework name and a Darwin target's root holds, each
   found where clang finds it, for the driver gate (1.6.175): <Fw/H.h> is Fw.framework/Headers/H.h, else its PrivateHeaders/H.h,
   a framework's header finds its own frameworks, and a Linux target's root holds no framework directory */
#if __has_include(<Qux/Qux.h>)
#include <Qux/Qux.h>
int f1 = QUX + OTHER + DEEP;
#endif
#if __has_include(<Qux/Priv.h>)
#include <Qux/Priv.h>
int f2 = PRIV;
#endif
#if __has_include(<Qux/UseSub.h>)
#include <Qux/UseSub.h>
int f3 = USESUB;
#endif
#if __has_include(<Qux/deep/d.h>)
#include <Qux/deep/d.h>
int f4 = DEEP;
#endif
#if __has_include(<Baz/Baz.h>)
#include <Baz/Baz.h>
int f5 = BAZ;
#endif
#if __has_include(<Foo/Foo.h>)
#include <Foo/Foo.h>
int f6 = FOO;
#endif
#if __has_include(<Zed/Zed.h>)
#include <Zed/Zed.h>
int f7 = ZED;
#endif
#if __has_include(<Bar/Bar.h>)
#include <Bar/Bar.h>
int f8 = BAR;
#endif
#if __has_include(<Sub/Sub.h>)
int f9 = 1;
#endif
int f0;
int main(void) { return f0; }
