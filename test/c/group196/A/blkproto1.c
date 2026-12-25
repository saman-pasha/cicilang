// (1.6.218) a block's declaration with no prototype has the visible prototype, a library header's too: the arguments are converted
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
int kr(c, f) char c; float f; { return c + f; }
double half(double x) { return x / 2; }
int main(void) { double atof(); double sqrt(); int abs(); int kr(); int half2 = 1; double half(); extern long labs(); printf("%g %g %d\n", atof("3"), sqrt(4), abs(-1)); printf("%d %g %ld\n", kr(300, 2.5), half(3), labs(-3)); return 0; }
