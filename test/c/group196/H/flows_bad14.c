/* a flow of a flow */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; }; static void cp(struct S *d, const struct S *s) { d->p = s->p; } static void cp2(struct S *d, const struct S *s) { struct S t; cp(&t, s); cp(d, &t); }
int main(void) { struct S a, c; { char b[4] = "abc"; a.p = b; cp2(&c, &a); } printf("%s\n", c.p); return 0; }
