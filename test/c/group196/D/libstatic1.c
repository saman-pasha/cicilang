/* a `static' declaration of what a library header declared before it, each refused with the header's line (1.6.196) */
#include <stdio.h>
#include <string.h>
#include <math.h>
static int puts(const char *s) { return 0; }
static size_t strlen(const char *s);
static double fabs(double x) { return x < 0 ? -x : x; }
static int mine(void) { return 1; }
static int abs(int);   /* no header of the file declares it */
int main(void) { return puts("a") + mine(); }
static int abs(int x) { return x; }
