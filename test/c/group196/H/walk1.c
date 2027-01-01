// a function that walks over the elements of what it is handed, and changes nothing that they own
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; float w[2]; } rec;
typedef struct node { own char *name; own struct node *next; int k; } node;
static int sum1(rec *p, int n) { int c = 0; for (rec *q = p; q != p + n; q++) c += q->k; return c; }
static int sum2(rec *p, int n) { int c = 0; for (int i = 0; i < n; i++) c += p[i].k; return c; }
static int sum3(rec *p, rec *e) { int c = 0; while (p != e) c += p++->k; return c; }
static int sum4(rec *p, int n) { int c = 0; rec *q, *e; q = p; e = p + n; while (q < e) { c += q->k; q += 1; } return c; }
static void scale(rec *p, int n, float f) { for (int i = 0; i < n; i++) { p[i].w[0] *= f; p[i].w[1] = p[i].w[0] + 1; (p + i)->k++; } }
static void number(rec *p, int n) { for (rec *q = p + n - 1; q >= p; q--) q->k = (int)(q - p) * 10; }
static size_t names(rec *p, int n) { size_t t = 0; for (rec *q = p; n--; q++) if (q->name) t += strlen(q->name); return t; }
static void show(rec *p, int n) { for (rec *q = p, *e = p + n; q < e; ++q) printf("%d:%s ", q->k, q->name ? q->name : "-"); printf("%g\n", p[1].w[1]); }
static int depth(node *l) { int d = 0; for (node *q = l; q; q = q->next) d += q->k; for (; l; l = l->next) d++; return d; }
static void all(rec *p, int n) { number(p + 1, n - 1); scale(&p[1], n - 1, 2); show(p, n); }
static int most(rec *p, int n) { rec *m = p; for (int i = 1; i < n; i++) if (p[i].k > m->k) m = p + i; return m->k; }
int main(void) {
  own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; r[0].k = 2; r[1].k = 5;
  printf("%d %d %d %d\n", sum1(r, 3), sum2(r, 3), sum3(r, r + 3), sum4(r, 3)); scale(r, 3, 2); number(r, 3); show(r, 3); all(r, 3); printf("%d %zu\n", most(r, 3), names(r, 3)); free(r);
  rec one[2] = {{NULL, 1, {1, 2}}, {NULL, 2, {3, 4}}}; one[0].name = strdup("one"); const char *b = one[0].name; scale(one, 2, 3); int s = sum1(one, 2); if (b) printf("%s %d %zu\n", b, s, names(one, 2)); free(one[0].name);
  node n = {NULL, NULL, 4}; n.name = strdup("n"); n.next = calloc(1, sizeof(node)); const char *c = n.name; int d = depth(&n); if (c) printf("%s %d\n", c, d); free(n.next); free(n.name);
  return 0;
}
