/* an initializer called over a struct that holds memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void init(struct S *s) { s->a = NULL; s->k = 0; }
int main(void) { struct S s; init(&s); s.a = strdup("x"); init(&s); free(s.a); return s.k; }
