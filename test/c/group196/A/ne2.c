#include <stdio.h>
void t(int x) { println("%d\n", x); }
int println(const char *f, int x) { return printf(f, x); }
