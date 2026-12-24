/* a member copied out of a parameter's object, read after its source's end */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; int n; }; static void cp(struct S *d, const struct S *s) { d->p = s->p; d->n = s->n; }
int main(void) { struct S a, c; { char b[4] = "abc"; a.p = b; a.n = 1; cp(&c, &a); } printf("%s\n", c.p); return 0; }
