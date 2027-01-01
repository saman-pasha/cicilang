/* print, which rint of <math.h> is as near to as printf */
#include <stdio.h>
#include <math.h>
void t(int x) { print("%d\n", x); }
int print(const char *f, int x) { return printf(f, x); }
