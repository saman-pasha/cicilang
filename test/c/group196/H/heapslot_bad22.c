/* a slot moved out, its borrow read after the free */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); const char *b = v[1].a; own char *t = move(v[1].a); free(t); puts(b); free(v); return 0; }
