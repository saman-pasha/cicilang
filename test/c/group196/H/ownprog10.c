/* a matrix as an array of rows, one block each */
#include <stdio.h>
#include <stdlib.h>
struct row { own double *x; }; struct mat { own struct row *r; int n, m; };
static void mfree(struct mat *a) { for (int i = 0; i < a->n; i++) free(a->r[i].x); free(a->r); a->r = NULL; a->n = 0; }
static int mnew(struct mat *a, int n, int m) { a->n = 0; a->m = m; a->r = calloc((size_t)n, sizeof *a->r); if (!a->r) return -1; for (int i = 0; i < n; i++) { a->r[i].x = calloc((size_t)m, sizeof(double)); if (!a->r[i].x) { mfree(a); return -1; } a->n = i + 1; } return 0; }
static void mul(const struct mat *a, const struct mat *b, struct mat *c) { for (int i = 0; i < a->n; i++) for (int j = 0; j < b->m; j++) { double s = 0; for (int k = 0; k < a->m; k++) s += a->r[i].x[k] * b->r[k].x[j]; c->r[i].x[j] = s; } }
static void swap_rows(struct mat *a, int i, int j) { own double *t = move(a->r[i].x); a->r[i].x = move(a->r[j].x); a->r[j].x = t; }
int main(void) { struct mat a, b, c; if (mnew(&a, 2, 3)) return 1; if (mnew(&b, 3, 2)) { mfree(&a); return 1; } if (mnew(&c, 2, 2)) { mfree(&a); mfree(&b); return 1; } for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) { a.r[i].x[j] = i + j; b.r[j].x[i] = i * j + 1; } mul(&a, &b, &c); swap_rows(&c, 0, 1); for (int i = 0; i < 2; i++) printf("%g %g\n", c.r[i].x[0], c.r[i].x[1]); mfree(&a); mfree(&b); mfree(&c); return 0; }
