/* a result that a local keeps, a road of failure that leaves a field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct R { own char *a; own char *b; };
static int fill(struct R *r, const char *x) { int rc = -1; r->a = r->b = NULL; r->a = strdup(x); if (!r->a) goto out; r->b = strdup("b"); if (!r->b) goto out; rc = 0; out: return rc; } int main(void) { struct R r; if (fill(&r, "x") != 0) return 1; puts(r.a); free(r.a); free(r.b); return 0; }
