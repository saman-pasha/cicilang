#include <stdio.h>
#if -1 > 0u
int a = 1;
#else
int a = 0;
#endif
#if (0u - 1) == 18446744073709551615u
int b = 1;
#else
int b = 0;
#endif
#if 0xffffffffffffffff + 1 == 0
int c = 1;
#else
int c = 0;
#endif
#if (1u << 63 << 1) == 0
int d = 1;
#else
int d = 0;
#endif
#if -9223372036854775807 - 1 < 0
int e = 1;
#else
int e = 0;
#endif
#if (1ll << 63) < 0
int f = 1;
#else
int f = 0;
#endif
#if ~0 < 0 && ~0u > 0
int g = 1;
#else
int g = 0;
#endif
#if (2 || 1u) - 2 < 0
int h = 1;
#else
int h = 0;
#endif
#if (1 ? -1 : 0u) > 0
int i = 1;
#else
int i = 0;
#endif
int main(void) { printf("%d %d %d %d %d %d %d %d %d\n", a, b, c, d, e, f, g, h, i); return 0; }
