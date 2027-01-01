#include <stdio.h>
#include <math.h>
int a = 1.5L > 1.25L, b = 0.5L == 0.5, c = 1e4000L > 1e300, d = HUGE_VAL > 1, e = -HUGE_VAL < 1.0, f = NAN == NAN, g = NAN != NAN, h = 0.1L ? 1 : 2, i = !0.0L, j = NAN > 1, k = 1.0L >= 1.0, l = HUGE_VAL == HUGE_VALL, m = NAN ? 5 : 6;
int main(void) { printf("%d%d%d%d%d%d%d%d%d%d%d%d%d\n", a, b, c, d, e, f, g, h, i, j, k, l, m); return 0; }
