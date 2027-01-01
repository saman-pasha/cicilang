/* a pointer that may name another struct than the one of the call: the memory of s stays */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void clear(struct S *s) { free(s->a); s->a = NULL; }
int main(int c, char **v) { (void)v; struct S s = {0}, t = {0}; s.a = strdup("s"); struct S *q = c > 1 ? &s : &t; clear(q); return s.k; }
