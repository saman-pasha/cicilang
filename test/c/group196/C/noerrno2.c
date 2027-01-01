#include <stdio.h>
#include <math.h>
#include <errno.h>
volatile double z = -1.0;
int main(void) { errno = 0; double r = sqrt(z); printf("%d %d\n", isnan(r) != 0, errno == EDOM); printf("%.3f %.3f\n", sin(z), pow(2.0, 3.0)); return 0; }
