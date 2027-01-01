/* a function that hands the struct on does what the next one does */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void fill(struct S *s) { free(s->a); s->a = strdup("x"); }
static void deep(struct S *s) { if (s->k) fill(s); }
int main(void) { struct S s = {0}; s.k = 1; deep(&s); return s.k - 1; }
