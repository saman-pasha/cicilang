// the value of a step over a pointer, kept in another (1.6.214)
#include <stdio.h>
#include <string.h>
static int tab[4] = {1, 2, 3, 4}, *gp = tab;
struct S { int *p; const char *s; };
static int post(int *p) { int *q = p++; return *q * 10 + *p; }
static int plus(int *p) { int *q = p++ + 1, *r = 1 + p--; return *q * 10 + *r; }
static int pre(int *p) { int *q; q = ++p + 1; int *z = &p++[1]; return *q * 100 + *z * 10 + *p; }
static int deep(int **pp) { int *q = (*pp)++; int *r = *pp; return *q * 10 + *r; }
static int member(struct S *s) { int *q = s->p++; const char *t = s->s++; return *q * 10 + *s->p + *t; }
static int *leaves(int *p) { int *q = p++; return q; }
static int *global(void) { int *q = gp++; return q; }
static char *next(char **sp) { char *start = *sp; while (**sp && **sp != ' ') (*sp)++; if (**sp) { char *z = (*sp)++; *z = 0; } return start; }
static int st(void) { static struct S t; t.p = gp--; return *t.p; }
static int join(int **a) { int *q; if (a) q = *a++; else q = gp++; return *q; }
static int held(void) { int *const *z; int *q = gp++; z = &q; return **z; }
static int kept(struct S *t) { static int *k; k = gp--; int *q = 0; q = t->p++; return *k * 10 + (q ? *q : 0); }
static int more[3] = {7, 8, 9}; static struct S gs = {more}, *gsp = &gs;
static int loaded(void) { int *q = gsp->p++; return *q; }
int main(void) {
  int a[5] = {1, 2, 3, 4, 5}, *w = a; struct S s = {a, "xy"}; char line[] = "one two three", *l = line;
  printf("%d %d %d %d %d\n", post(a), plus(a), pre(a), deep(&w), member(&s));
  printf("%d %d %d\n", *leaves(a + 1), *global(), *gp);
  int *aa[1] = {a}; printf("%d %d %d %d ", st(), join(aa), join(0), held()); printf("%d ", kept(&s)); printf("%d %d\n", loaded(), loaded());
  while (*l) printf("%s|", next(&l));
  const char *u = "abc", *v = u++; char c = *v++; printf("%c%c%c\n", c, *u, *v);
  return 0;
}
