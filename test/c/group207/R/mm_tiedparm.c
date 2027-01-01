#ifdef CCL
#define TIE(x) tie x
#else
#define TIE(x)
#endif
#include <stdio.h>
struct L { const char *n; int k; }; struct M { int a; struct L in; }; struct Two { const char *a, *b; };
static struct L up(struct L l) TIE(l) { l.k++; return l; }
static struct L skip(struct L l) TIE(l) { while (l.n[0] == ' ') l.n++; return l; }
static struct L inner(struct M m) TIE(m) { return m.in; }
static struct L lit(struct L l, int k) TIE(l) { if (k) l.n = "lit"; return l; }
static struct L re(const char *s, struct L m) TIE(s) { m.n = s; return m; }
static struct L by(struct L l, struct L m) TIE(l) { struct L r; r = l; r.k = m.k; return r; }
static const char *end(struct L l) TIE(l) { const char *p = l.n; while (p[1]) p++; return p; }
static struct L first(struct Two t, struct L m) TIE(t) { struct Two u = t; m.n = u.b; return m; }
int main(void) {
  struct L a = { "  xyz", 1 }, b = { "bbb", 7 }; struct M m = { 3, { "in", 4 } }; struct Two t = { "p", "q" }; char s[4] = "loc";
  struct L c = skip(up(a)), d = inner(m), e = lit(b, 1), f = lit(b, 0), g = re(s, b), h = by(a, b), i = first(t, b);
  printf("%s%d %s%d %s %s %s%d %s%d %s %s%d\n", c.n, c.k, d.n, d.k, e.n, f.n, g.n, g.k, h.n, h.k, end(b), i.n, i.k); return 0;
}
