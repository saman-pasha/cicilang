#define M (9223372036854775807 + 1)
#if M < 0
int a = 1;
#elif 3 * 5
int a = 2;
#endif
#if 0
#elif 9223372036854775807 * 2 == -2
int b = 1;
#else
int b = 0;
#endif
#if 0 && (1 / 0)
#endif
#if 1 || (9223372036854775807 + 1)
int c = 1;
#endif
#if (0 ? 9223372036854775807 + 1 : 3) == 3
int d = 1;
#endif
#if -9223372036854775807 - 2 > 0
int e = 1;
#endif
#if (-9223372036854775807 - 1) / -1 < 0
int f = 1;
#endif
#if -(-9223372036854775807 - 1) < 0
int g = 1;
#endif
#if -1 << 63 < 0 && -1 << 64 == 0 && -8 >> 1 == -4 && -8 >> 70 == -1 && 5 >> 64 == 0
int h = 1;
#endif
#if 0x8000000000000000 > 0 && 0xffffffffffffffff == -1 && 18446744073709551615u == ~0u
int i = 1;
#endif
#if -5 % 3 == -2 && -5 / 2 == -2 && 5u - 6 > 0 && (-1 & 3u) == 3 && (2 , 3) == 3
int j = 1;
#endif
#if 'a' == 97 && '\377' < 0 && L'a' == 97 && !0 && !!5 == 1 && ~0 == -1
int k = 1;
#endif
#if __INT_MAX__ + 1 > 0 && 2147483647 + 1 > 0 && 1 << 40 > 0 && -1 < 0 && (1 ? -1 : 0u) > 0
int l = 1;
#endif
#if __LONG_LONG_MAX__ > 0 && __SIZE_MAX__ == ~0ull && 0u - 1 == __SIZE_MAX__ && 0b101 == 5 && 010 == 8 && 100ull * 3 == 300l
int m = 1;
#endif
#include "ppif1h.h"
#ifndef FOO
#if FOO + 9223372036854775807 + BAR == 0 || (9223372036854775807 + 1 == 0) 
#endif
#endif
int main(void) { return a + b + c + d + e + f + g + h + i + j + k + l + m == 13; }
