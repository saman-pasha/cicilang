/* ... and one of external linkage */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
void name(struct S *s, const char *t) { s->a = strdup(t); }
int main(void) { struct S s = {0}; name(&s, "a"); name(&s, "b"); free(s.a); return s.k; }
