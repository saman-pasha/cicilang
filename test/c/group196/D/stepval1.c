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
int main(void) {
  int a[5] = {1, 2, 3, 4, 5}, *w = a; struct S s = {a, "xy"}; char line[] = "one two three", *l = line;
  printf("%d %d %d %d %d\n", post(a), plus(a), pre(a), deep(&w), member(&s));
  printf("%d %d %d\n", *leaves(a + 1), *global(), *gp);
  while (*l) printf("%s|", next(&l));
  const char *u = "abc", *v = u++; char c = *v++; printf("%c%c%c\n", c, *u, *v);
  return 0;
}
