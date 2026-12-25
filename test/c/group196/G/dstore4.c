/* a name that <math.h> asks, whose -D names another -D's name: the header declares each build's own (1.6.196) */
#include <math.h>
#include <stdio.h>
#undef logb
#undef mylogb
int main(void) { printf("%g\n", DCL4(2)); return 0; }
double DCL4(double x) { return x * 3; }
