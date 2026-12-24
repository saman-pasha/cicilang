/* a local of two parameters */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; }; static void two(struct S *d, const char *a, const char *b, int c) { const char *r = a; if (c) r = b; d->p = r; }
int main(void) { struct S s; static char x[4] = "xy"; { char y[4] = "ab"; two(&s, x, y, 1); } puts(s.p); return 0; }
