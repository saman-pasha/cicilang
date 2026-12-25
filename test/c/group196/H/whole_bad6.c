/* ... handed by value */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void eat(struct S s) { puts(s.a); free(s.a); }
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("x"); eat(*h); free(h->a); free(h); return 0; }
