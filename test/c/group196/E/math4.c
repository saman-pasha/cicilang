#include <stdio.h>
double ceil(double x) { return x + 3; }
double sin(double x) { return 9; }
int abs(int x) { return x + 5; }
int main(void) { printf("%g %g %d\n", ceil(4.0), sin(0.0), abs(-3)); return 0; }
