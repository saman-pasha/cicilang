/* two arguments name one struct */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void two(struct S *a, struct S *b) { free(b->a); b->a = NULL; free(a->a); a->a = strdup("t"); }
int main(void) { struct S s = {0}; two(&s, &s); return s.k; }
