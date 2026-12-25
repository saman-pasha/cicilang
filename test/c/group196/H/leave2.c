/* a local of an initializer that has the name of a function of the file */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static int len(struct S *s) { return s->a ? (int)strlen(s->a) : 0; }
static void born(struct S *s) { int len = 3; s->a = NULL; s->k = len; }
int main(void) { struct S s; born(&s); s.a = strdup("four"); char *p = s.a; int n = len(&s); printf("%s %d %d\n", p, n, s.k); free(s.a); return 0; }
