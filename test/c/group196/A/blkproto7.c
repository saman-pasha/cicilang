// (1.6.218) a file's declaration with no prototype after a library header's
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
double sqrt();
extern double pow(), atof();
long labs();
int main(void) { printf("%g %g %g %ld\n", sqrt(4), pow(2, 3), atof("2.5"), labs(-3)); return 0; }
