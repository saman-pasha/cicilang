/* a call through a pointer of more than one function may do anything */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void fill(struct S *s) { free(s->a); s->a = strdup("x"); }
static void none(struct S *s) { s->k = 1; }
static void by(struct S *s, void (*f)(struct S *)) { f(s); }
int main(void) { struct S s = {0}; by(&s, none); by(&s, fill); return s.k - 1; }
