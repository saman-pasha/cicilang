/* ... out of what an owner points to, whose field is freed too */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("x"); struct S t = *h; free(t.a); free(h->a); free(h); return 0; }
