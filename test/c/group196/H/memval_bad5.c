/* ... and stored into the caller's object */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct bus { const char *q; };
static void out(struct bus *b) { const char **v = calloc(2, sizeof *v); if (!v) return; char w[4] = "abc"; v[0] = w; b->q = v[0]; free(v); }
int main(void) { struct bus b = {0}; out(&b); if (b.q) puts(b.q); return 0; }
