/* a literal's store beside a member's, a local that two parameters give and a parameter given another's value: each a flow (refused until 1.6.201) */
#include <stdio.h>
struct tok { const char *s; int n; };
static void f(struct tok *t, struct tok *u, const char *s) { t->s = s; t->n = 1; *u = (struct tok){ s, 1 }; }
static void pick(char *s, char *t, char **out, int c) { char *p = s; if (c) p = t; *out = p; }
static void re(char *s, char *t, char **out) { s = t; *out = s; }
int main(void) { char x[4] = "x", a[4] = "a", b[4] = "b"; char *o; struct tok t, u; f(&t, &u, x); printf("%s%d %s%d\n", t.s, t.n, u.s, u.n); pick(a, b, &o, 0); puts(o); pick(a, b, &o, 1); puts(o); re(b, a, &o); puts(o); return 0; }
