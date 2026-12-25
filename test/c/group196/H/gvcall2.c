// an own array of records that functions fill, change and empty: by the whole array, an element, a loop over the elements, a local pointer
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; own char *b; int k; } rec;
static void fill(rec *p, int n) { for (int i = 0; i < n; i++) { char t[16]; snprintf(t, sizeof t, "n%d", i); p[i].name = strdup(t); p[i].k = i; } }
static void rel(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); p[i].name = NULL; } }
static void rel2(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); free(p[i].b); } }
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
static void both(rec *p, const char *s) { set(p, s); free(p->b); if (asprintf(&p->b, "<%s>", s) < 0) p->b = NULL; }
static void clr(rec *p) { free(p->name); p->name = NULL; }
static void put(rec *p, const char *s) { clr(p); free(p->b); *p = (rec){strdup(s), NULL, 7}; }
int main(void) {
  own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; fill(r, 3); printf("%s ", r[1].name ? r[1].name : "-"); rel(r, 3); free(r);
  own rec *s = calloc(3, sizeof(rec)); if (!s) return 1; fill(s, 3); for (int i = 0; i < 3; i++) clr(&s[i]); free(s);
  own rec *t = calloc(3, sizeof(rec)); if (!t) return 1; set(&t[1], "x"); set(t + 2, "y"); printf("%s ", t[2].name ? t[2].name : "-"); free(t[1].name); clr(&t[2]); free(t);
  own rec *u = calloc(3, sizeof(rec)); if (!u) return 1; for (int i = 0; i < 3; i++) both(&u[i], "z"); put(&u[1], "w"); printf("%s %s\n", u[0].b ? u[0].b : "-", u[1].name ? u[1].name : "-"); rel2(u, 3); free(u);
  own rec *v = calloc(3, sizeof(rec)); if (!v) return 1; rec *q = v + 1; set(q, "q"); clr(q); set(&v[2], "a"); free(v[2].name); free(v); return 0;
}
