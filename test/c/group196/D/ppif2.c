#include <stdio.h>
#if (1 << 64)
int a = 1;
#else
int a = 0;
#endif
#if (1 << 63) < 0
int b = 1;
#else
int b = 0;
#endif
#if (1 >> 64) || (1 << -1)
int c = 1;
#else
int c = 0;
#endif
#if 9223372036854775807 + 1 < 0
int d = 1;
#else
int d = 0;
#endif
#if 9223372036854775808 > 0
int e = 1;
#else
int e = 0;
#endif
int main(void) { printf("%d %d %d %d %d\n", a, b, c, d, e); return 0; }
