/* roots.c: the headers of a root that -isysroot, --sysroot or $SDKROOT names, each found where clang finds it, for the driver
   gate (1.6.174): a Darwin target's root/usr/local/include before root/usr/include, a Linux target's root/usr/local/include,
   its multiarch directory, root/include and root/usr/include in that order; a header that a root has not is none */
#if __has_include(<rm1.h>)
#include <rm1.h>
int r1 = RM1;
#endif
#if __has_include(<rm2.h>)
#include <rm2.h>
int r2 = RM2;
#endif
#if __has_include(<rm3.h>)
#include <rm3.h>
int r3 = RM3;
#endif
#if __has_include(<rm4.h>)
#include <rm4.h>
int r4 = RM4;
#endif
int r0;
