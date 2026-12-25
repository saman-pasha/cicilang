/* a struct that owns copied through two pointers */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void copy(struct S *d, const struct S *s) { *d = *s; }
int main(void) { struct S s = {0}, t = {0}; s.a = strdup("w"); copy(&t, &s); free(s.a); free(t.a); return s.k; }
