/* a borrow of a field that the callee replaces, beside one that it leaves */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void fill(struct S *s) { free(s->a); s->a = strdup("x"); }
int main(void) { struct S s = {0}; s.a = strdup("f"); char *p = s.a; fill(&s); puts(p); free(s.a); return 0; }
