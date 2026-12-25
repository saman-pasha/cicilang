/* the second call's failure, the first one's memory lost */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; };
static int dup(struct S *s, const char *x) { s->a = strdup(x); return s->a ? 0 : -1; } int main(void) { struct S a, b; int r; r = dup(&a, "x"); if (r) return 1; r = dup(&b, "y"); if (r != 0) return 1; free(a.a); free(b.a); return 0; }
