/* the value of a stepped pointer is the pointer's, moved: a slot's, a local's, a literal's, a borrow's */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ps { const char *p; int n; };
static const char *g = "globals";
static int one(struct ps *l) { const char *s = ++l->p; return *s; }
static int two(struct ps *l) { const char *s = l->p++; const char *t; t = --l->p; const char *u = l->p += 2; return *s + *t + *u; }
static int word(struct ps *l, char *out) { const char *s = ++l->p; while (*l->p && *l->p != '"') ++l->p; int n = (int)(l->p - s); memcpy(out, s, n); out[n] = 0; if (*l->p) ++l->p; return n; }
static int tok(const char **p) { const char *s = (*p)++; return *s; }
int main(void) {
  struct ps l = { "abcdefgh", 0 }; printf("%d %d\n", one(&l), two(&l));
  const char *q = l.p, *r = ++q, *k = q++; printf("%s %s %s\n", r, k, q);
  const char *s = g++; printf("%s %s\n", s, g);
  struct ps m = { "\"word\" x", 0 }; char b[16]; int n = word(&m, b); printf("%d %s [%s]\n", n, b, m.p);
  const char *z = "xyz"; int c = tok(&z); printf("%c %s\n", c, z);
  own char *o = strdup("owner"); if (!o) return 1;
  char *w = o, *v = ++w; puts(v); free(o);
  int a[4] = {1, 2, 3, 4}, *i = a; int *j = i++; int *h = i += 2; printf("%d %d %d\n", *j, *h, *i);
  return 0;
}
