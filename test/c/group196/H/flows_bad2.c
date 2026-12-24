/* a record copied whole, handed out with a local's array */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; int n; }; static void cp(struct S *d, const struct S *s) { *d = *s; }
static struct S g(void) { char b[4] = "abc"; struct S a = { b, 1 }, c; cp(&c, &a); return c; }
int main(void) { struct S s = g(); printf("%s\n", s.p); return 0; }
