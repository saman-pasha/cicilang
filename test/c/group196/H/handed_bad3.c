/* ... a parameter handed on */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static int show(struct S *s) { return s->a ? s->a[0] : 0; }
static int peek(const struct S *s) { return s->a ? s->a[0] : 0; }
static void setk(struct S *s, int k) { s->k = k; }
static int f(struct S *s) { free(s->a); int n = show(s); s->a = NULL; return n; }
int main(void) { struct S s = {0}; s.a = strdup("x"); return f(&s) == 0; }
