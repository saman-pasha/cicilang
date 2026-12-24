/* a list appended to through a pointer to a pointer, a flow of a flow, a sort of new memory, a reader, an iterator */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N1 { struct N1 *next; int v; }; static void app1(struct N1 **h, struct N1 *n) { struct N1 **p = h; while (*p) p = &(*p)->next; *p = n; }
static int main1(void) { struct N1 a = {0, 1}, b = {0, 2}, c = {0, 3}; struct N1 *h = 0; app1(&h, &a); app1(&h, &b); app1(&h, &c); for (struct N1 *q = h; q; q = q->next) printf("%d\n", q->v); return 0; }
struct S2 { const char *p; }; static void cp2(struct S2 *d, const struct S2 *s) { d->p = s->p; } static void cp22(struct S2 *d, const struct S2 *s) { struct S2 t; cp2(&t, s); cp2(d, &t); }
static int main2(void) { char b[4] = "abc"; struct S2 a = {b}, c; cp22(&c, &a); printf("%s\n", c.p); return 0; }
static void sortn3(const char **v, int n) { for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (strcmp(v[i], v[j]) > 0) { const char *t = v[i]; v[i] = v[j]; v[j] = t; } }
static int main3(void) { char *m = strdup("b"), *k = strdup("a"); if (!m || !k) { free(m); free(k); return 1; } const char *v[2] = {m, k}; sortn3(v, 2); printf("%s%s\n", v[0], v[1]); free(m); free(k); return 0; }
struct rd4 { const char *p, *e; }; static int get4(struct rd4 *r, const char **out, int n) { if (r->e - r->p < n) return -1; *out = r->p; r->p += n; return 0; }
static int main4(void) { char b[8] = "abcdef"; struct rd4 r = {b, b + 6}; const char *a, *c; if (get4(&r, &a, 2) || get4(&r, &c, 3)) return 1; printf("%.2s %.3s %d\n", a, c, (int)(r.e - r.p)); return 0; }
struct it5 { const char **v; int i, n; }; static int nx5(struct it5 *t, const char **o) { if (t->i >= t->n) return 0; *o = t->v[t->i++]; return 1; }
static int main5(void) { char x[2] = "a", y[2] = "b"; const char *v[2] = {x, y}; struct it5 t = {v, 0, 2}; const char *s; while (nx5(&t, &s)) printf("%s\n", s); return 0; }
int main(void) { return main1() | main2() | main3() | main4() | main5(); }
