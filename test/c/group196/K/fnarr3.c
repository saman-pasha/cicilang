#include <stdio.h>
typedef int row[3]; typedef const int ci;
int k1(const int x, volatile char c, int *const p, int *restrict q, register int r, row w, ci d); int k2(char *const v[], const row w2);
int main(void) { int (*a)(long) = k1; int (*b)(int) = printf; int (*c)(int) = k2; return 0; }
