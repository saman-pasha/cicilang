/* a road of the function gives the field nothing */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void init(struct S *s, int c) { if (c) s->a = NULL; s->k = c; }
int main(void) { struct S s; init(&s, 0); free(s.a); return s.k; }
