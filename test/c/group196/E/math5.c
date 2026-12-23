#include <stdio.h>
#include <stdlib.h>
#include <limits.h>
int f(short s, unsigned u, char c) { return abs(s) + abs(u) + abs(c) + abs((int) 3.7); }
int main(void) { volatile int k = -7; long l = -80000000000; printf("%d %d %ld %lld %d\n", abs(k), f(-3, 4, -5), labs(l), llabs(-5), abs(k + 7)); printf("%d\n", (abs)(-9)); int (*p)(int) = abs; printf("%d\n", p(-10)); return 0; }
