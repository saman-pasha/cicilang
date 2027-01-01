#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; const char *s; own char *o; }; union u { const char *s; long l; };
static void init(struct it *l, const char *s) { *l = (struct it){1, s, strdup(s)}; }
int main(void) { struct it x; init(&x, "lit"); puts(x.s); puts(x.o); free(x.o); char *h = strdup("heap"); init(&x, h); free(h); puts(x.s); free(x.o); return 0; }
