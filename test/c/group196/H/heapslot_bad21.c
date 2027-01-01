/* an element taken whole, its field read by an earlier borrow */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); const char *b = v[1].a; struct S t = move(v[1]); free(t.a); puts(b); free(v[1].a); free(v); return 0; }
