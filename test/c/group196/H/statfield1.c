// a borrow of a field that an object of static storage owns, kept across calls that leave the field (1.6.214)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
struct bag { vector<int> v; int n; };
struct tag { own char *name; int n; };
static struct bag g;
static void add(struct bag *b, int x) { push(b->v, x); b->n++; }
static void count(struct bag *b) { b->n += 10; }
static void mark(struct tag *b) { b->n += 10; }
static int total(const struct bag *b) { int t = 0; for (int i = 0; i < (int)len(b->v); i++) t += b->v[i]; return t; }
int main(void) {
    static struct bag s;
    add(&g, 1); add(&s, 5);
    int *p = &g.v[0], *q = &s.v[0];
    count(&g); count(&s);
    printf("%d %d %d %d\n", *p, *q, total(&g), total(&s));
    static struct tag k; k.name = strdup("nm"); const char *t = k.name; mark(&k); printf("%s %d\n", t, k.n); free(k.name);
    return 0;
}
