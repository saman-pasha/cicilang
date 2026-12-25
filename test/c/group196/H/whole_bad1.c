/* new memory stored whole over a struct that holds memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static struct S mk(void) { struct S s = {0}; s.a = strdup("m"); return s; }
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("x"); *h = mk(); free(h->a); free(h); return 0; }
