// (1.6.218) ... beside library headers
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
int m(int a) { return a; }
int m();
int ma(float a);
int ma();
int k(void) { double atof(); double sqrt(); int abs(); char *getenv(); return atof("3") + sqrt(4) + abs(-1) + (getenv("NOSUCHXX") != 0); }
