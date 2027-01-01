/* a function that others may call by a pointer keeps the rule of a whole struct */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void init(struct S *s) { s->a = strdup("i"); s->k = 0; }
static void by(void (*f)(struct S *), struct S *s) { f(s); f(s); }
int main(void) { struct S s = {0}; by(init, &s); free(s.a); return s.k; }
