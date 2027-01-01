#include <stdio.h>
void t(int x) { print("%d\n", x); }
int print(const char *f, int x) { return printf(f, x); }
