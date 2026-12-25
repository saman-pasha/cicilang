/* new memory stored over the memory of one of the structs that the pointer may name */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
int main(int c, char **v) { (void)v; struct S s = {0}, t = {0}; s.a = strdup("s"); struct S *q = c > 5 ? &t : &s; q->a = strdup("x"); free(s.a); free(t.a); return s.k; }
