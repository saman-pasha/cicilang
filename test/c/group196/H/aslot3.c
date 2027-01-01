/* uses that stay as they were: an element copied whole, its address stored, a memmove, a local pointer that takes another object too */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
struct H { struct V *v; };
static struct V *kept;
static void drop(struct V *v) { free(v->data); v->data = NULL; }
static void set(struct V *v, const char *s) { free(v->data); v->data = strdup(s); v->n++; }
static void keep(struct V *v) { kept = v; }
static int a(void) { struct V t[2] = {0}; set(&t[0], "a"); struct V u = t[0]; puts(u.data); free(u.data); return 0; }
static int b(void) { struct V t[2] = {0}; set(&t[0], "b"); set(&t[1], "c"); drop(&t[0]); memmove(&t[0], &t[1], sizeof t[0]); puts(t[0].data); drop(&t[0]); return 0; }
static int c(void) { struct V t[2] = {0}, w = {0}; struct V *p = &w; p = &t[1]; set(p, "d"); puts(t[1].data); drop(p); return w.n; }
static int d(void) { struct V t[2] = {0}; struct H h = { t }; set(h.v, "e"); puts(t[0].data); drop(h.v); return 0; }
static int e(void) { static struct V z[2]; struct V t[2] = {0}; set(&t[1], "f"); keep(z); puts(t[1].data); drop(&t[1]); return kept == z; }
int main(void) { a(); b(); c(); d(); printf("%d\n", e()); return 0; }
