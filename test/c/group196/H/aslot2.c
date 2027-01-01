/* ... handed to functions of the unit, to memset and qsort, rows, elements given in braces */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static void set(struct V *v, const char *s) { free(v->data); v->data = strdup(s); v->n++; }
static void drop(struct V *v) { free(v->data); v->data = NULL; }
static void all(struct V *v, int n) { for (int i = 0; i < n; i++) set(&v[i], "all"); }
static void shift(struct V *v, int n) { memmove(v, v + 1, (n - 1) * sizeof *v); }
static int cmp(const void *a, const void *b) { return strcmp(((const struct V *)a)->data, ((const struct V *)b)->data); }
static int walk(void) { struct V t[3]; memset(t, 0, sizeof t); for (struct V *p = t; p < t + 3; p++) { p->data = strdup("w"); p->n = (int)(p - t); } int s = 0; for (struct V *p2 = t; p2 != &t[3]; ++p2) { s += p2->n; free(p2->data); } return s; }
static int sorts(void) { struct V t[3] = { { strdup("c"), 1 }, { strdup("a"), 2 }, { strdup("b"), 3 } }; qsort(t, 3, sizeof t[0], cmp); for (int i = 0; i < 3; i++) printf("%s%d ", t[i].data, t[i].n); puts(""); for (int i = 0; i < 3; i++) free(t[i].data); return 0; }
static int moves(void) { struct V t[3] = {0}; int n = 3; for (int i = 0; i < n; i++) set(&t[i], "m"); drop(&t[0]); shift(t, n); n--; for (int i = 0; i < n; i++) drop(&t[i]); return n; }
static int row(void) { struct V t[2][2] = {0}; t[1][0].data = strdup("r"); all(t[0], 2); puts(t[0][1].data); puts(t[1]->data); free(t[1][0].data); return t[0][1].n; }
int main(void) { printf("%d\n", walk()); sorts(); printf("%d\n", moves()); printf("%d\n", row()); return 0; }
