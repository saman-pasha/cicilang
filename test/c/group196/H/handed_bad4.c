/* ... a pointer that may name the struct */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static int show(struct S *s) { return s->a ? s->a[0] : 0; }
static int peek(const struct S *s) { return s->a ? s->a[0] : 0; }
static void setk(struct S *s, int k) { s->k = k; }
int main(int c, char **v) { (void)v; struct S s = {0}, t = {0}; s.a = strdup("x"); struct S *q = &s; if (c > 5) q = &t; free(s.a); int n = show(q); s.a = NULL; return n == 0; }
