/* ... given back out of a place that a parameter points to */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static struct S copy(const struct S *s) { return *s; }
int main(void) { struct S s = {0}; s.a = strdup("w"); struct S t = copy(&s); free(s.a); free(t.a); return s.k; }
