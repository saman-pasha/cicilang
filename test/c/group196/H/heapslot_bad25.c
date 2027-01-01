/* the field freed by its struct's name, then through a pointer that a record holds */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; }; struct P { struct S *in; }; struct A { struct S *in[2]; };
int main(void) { struct S s = { strdup("x"), 1 }; struct P p = { &s }; free(s.a); free(p.in->a); s.a = NULL; return 0; }
