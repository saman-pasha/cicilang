#include <stdio.h>
#define ON(c) c
int r[] = {
#if 2 || 1/0
1,
#endif
#if !(0 && 1 % 0) && (1 ? 5 : 1/0) == 5 && (0 ? 1 / 0 : 6) == 6
2,
#endif
#if 9223372036854775807 + 1 < 0
3,
#endif
#if 18446744073709551615u == -1
4,
#endif
#if -1 > 0u && 0u < -1
5,
#endif
#if 'ab' == 24930 && '\377' < 0 && L'a' == 97 && u'\xffff' > 0
6,
#endif
#if 0xffffffffffffffff > 0 && ~0u == 0xffffffffffffffff && 0x80000000 > -1
7,
#endif
#if (-9223372036854775807 - 1) / -1 < 0 && (-9223372036854775807 - 1) % -1 == 0
8,
#endif
#if 18446744073709551615u / 10 == 1844674407370955161 && 18446744073709551615u % 10 == 5 && 0xfffffffffffffffeu / 0xffffffffffffffffu == 0
9,
#endif
#if 1 << 63 < 0 && 1 << 64 == 0 && -1 >> 63 == -1 && -1 >> 70 == -1 && 0xffffffffffffffffu >> 60 == 15
10,
#endif
#if 9223372036854775807 * 3 == 9223372036854775805 && 4611686018427387904 * 4 == 0
11,
#endif
#if 10000000000000000000 > 0 && 1 + 2 * 3 - 4 == 3 && (1 | 6) == 7 && (5 ^ 1) == 4 && (6 & 3) == 2
12,
#endif
#if 0 ? 1 : 0 ? 2 : 3
13,
#endif
#if (2, 0 , 7) == 7
14,
#endif
#if true
15,
#elif false || ON(1)
16,
#endif
#if 0 && true
#else
17,
#endif
};
int main(void) { for (unsigned i = 0; i < sizeof r / sizeof *r; i++) printf("%d ", r[i]); puts(""); return 0; }
