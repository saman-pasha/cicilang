#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; const char *s; own char *o; }; union u { const char *s; long l; };
static void init(struct it *l, const char *s) { *l = (struct it){1, s, NULL}; }
int main(void) { struct it x; { char w[3] = "ab"; init(&x, w); puts(x.s); } puts(x.s); return 0; }
