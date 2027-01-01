/* an own member of a union and of a struct's union, never freed: is the leak refused? */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
union u { own char *o; int n; };
struct v { int k; union u u; };
int main(void) { struct v x; x.k = 1; x.u.o = strdup("ab"); puts(x.u.o); return 0; }
