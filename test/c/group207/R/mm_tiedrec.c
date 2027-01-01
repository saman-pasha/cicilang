#ifdef CCL
#define TIE(x) tie x
#else
#define TIE(x)
#endif
#include <stdio.h>
struct L { const char *n; int k; };
static struct L same(struct L l) TIE(l) { return l; }
static struct L mk(const char *n) TIE(n) { struct L l = { n, 1 }; return l; }
static struct L up(struct L l) TIE(l) { l.k++; return l; }
int main(void) {
  struct L a = { "x", 1 }; struct L b = same(a); struct L c; c = up(b); struct L d = same((struct L){ "q", 7 }); struct L e = up(up(same(d))); struct L f = same(mk("m")); char s[3] = "zz"; struct L g = same(mk(s)); struct L h = same(b.k ? a : c);
  printf("%s %s %s%d %s%d %s%d %s %s %s\n", a.n, b.n, c.n, c.k, d.n, d.k, e.n, e.k, f.n, g.n, h.n);
  return 0;
}
