/* functions that take a struct by a pointer that is not const and read its records: the caller keeps what it borrowed of them */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct rec { own char *name; int score; };
struct recs { own struct rec *v; int n; };
static struct rec *end(struct recs *a) tie a { return a->v + a->n; }
static int *score(struct recs *a, int i) tie a { return &a->v[i].score; }
static const struct rec *look(struct recs *a, int i) tie a { return a->v + i; }
static int f_index(struct recs *a) { return a->v[0].score; }
static int f_star(struct recs *a) { return (*a->v).score; }
static int f_arrow(struct recs *a) { return (a->v + 1)->score; }
static int f_test(struct recs *a) { if (a->v[0].name == NULL) return 1; return 0; }
static int f_len(struct recs *a) { size_t n = strlen(a->v[0].name); return (int)n; }
static int twice(int x) { return 2 * x; }
static int f_num(struct recs *a) { int n; n = twice(a->v[1].score); return n; }
static void f_show(struct recs *a) { for (int i = 0; i < a->n; i++) printf("%s%d ", a->v[i].name, a->v[i].score); puts(""); }
static int f_var(struct recs *a) { int s = a->v[1].score; return s; }
static void f_set(struct recs *a) { int *p = score(a, 0); *p = 7; }
static int f_look(struct recs *a) { const struct rec *r = look(a, 1); return r->score; }
int main(void) {
  struct recs a = {calloc(2, sizeof(struct rec)), 2}; if (!a.v) return 1;
  for (int i = 0; i < 2; i++) { a.v[i].name = strndup("ab", i + 1); a.v[i].score = i + 3; }
  int s = 0; for (struct rec *r = a.v; r != end(&a); ++r) s += r->score; printf("%d\n", s);
  { char *b = a.v[0].name; s = f_index(&a); puts(b); } { char *b = a.v[0].name; s += f_star(&a); puts(b); } { char *b = a.v[0].name; s += f_arrow(&a); puts(b); }
  { char *b = a.v[0].name; s += f_test(&a); puts(b); } { char *b = a.v[0].name; s += f_len(&a); puts(b); } { char *b = a.v[0].name; s += f_num(&a); puts(b); }
  { char *b = a.v[0].name; f_show(&a); puts(b); } { char *b = a.v[0].name; s += f_var(&a); puts(b); } { char *b = a.v[0].name; f_set(&a); puts(b); } { char *b = a.v[0].name; s += f_look(&a); puts(b); }
  printf("%d\n", s); for (int i = 0; i < a.n; i++) free(a.v[i].name); free(a.v); return 0;
}
