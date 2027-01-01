/* flows of a conditional's arms, a literal's items, a local of two parameters, a computed pointer, a pointer member's object, another flow's local */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// an insertion sort of an array of strings
static void srt1(const char **v, int n) { for (int i = 1; i < n; i++) { const char *x = v[i]; int j = i - 1; while (j >= 0 && strcmp(v[j], x) > 0) { v[j + 1] = v[j]; j--; } v[j + 1] = x; } }
static int main1(void) { char a[4] = "c", b[4] = "a", c[4] = "b"; const char *v[3] = {a, b, c}; srt1(v, 3); printf("%s%s%s\n", v[0], v[1], v[2]); return 0; }
// strtok's places stored through an array parameter
static int split2(char *s, char **out, int max) { int n = 0; for (char *t = strtok(s, " "); t && n < max; t = strtok(NULL, " ")) out[n++] = t; return n; }
static int main2(void) { char b[16] = "a bc d"; char *v[4]; int n = split2(b, v, 4); printf("%d %s %s %s\n", n, v[0], v[1], v[2]); return 0; }
// argv's words stored in a record
struct O3 { const char *name; const char *file; };
static void opts3(struct O3 *o, int n, char **v) { for (int i = 0; i < n; i++) { if (!strcmp(v[i], "-n") && i + 1 < n) o->name = v[++i]; else o->file = v[i]; } }
static int main3(void) { char a[4] = "-n", b[4] = "x", c[4] = "f"; char *v[3] = {a, b, c}; struct O3 o = {0, 0}; opts3(&o, 3, v); printf("%s %s\n", o.name, o.file); return 0; }
// a member of a parameter's object stored in a global
struct S4 { const char *p; };
static const char *g4;
static void setg4(const struct S4 *s) { g4 = s->p; }
static int main4(void) { static char b[4] = "abc"; struct S4 s = {b}; setg4(&s); puts(g4); return 0; }
// a record of a parameter made in a local, then stored whole
struct S5 { const char *p; int n; };
static void f5(struct S5 *d, const char *s) { struct S5 t = { s, 2 }; t.n++; *d = t; }
static int main5(void) { char b[4] = "abc"; struct S5 s; f5(&s, b); printf("%s %d\n", s.p, s.n); return 0; }
// a parameter pushed into an array member at a computed index
struct K6 { const char *v[4]; int n; };
static void push6(struct K6 *k, const char *s) { k->v[k->n++] = s; }
static int main6(void) { char b[4] = "abc"; struct K6 k = {{0}, 0}; push6(&k, b); push6(&k, b + 1); printf("%s %s\n", k.v[0], k.v[1]); return 0; }
// a flow of a conditional's value: valid C, refused in the callee
struct tok7 { const char *s; int n; };
static void fill7(struct tok7 *t, const char *s, int skip) { t->s = skip ? s + 1 : s; t->n = skip; }
static int main7(void) { char b[4] = "abc"; struct tok7 t; fill7(&t, b, 1); puts(t.s); return 0; }
// a flow of a compound literal's value
struct tok8 { const char *s; int n; };
static void fill8(struct tok8 *t, const char *s, int n) { *t = (struct tok8){ s, n }; }
static int main8(void) { char b[4] = "abc"; struct tok8 t; fill8(&t, b, 3); printf("%s %d\n", t.s, t.n); return 0; }
// a flow of a local that two parameters may give
struct pick9 { const char *best; };
static void longer9(struct pick9 *o, const char *a, const char *b) {
    const char *r = a;
    if (strlen(b) > strlen(a)) r = b;
    o->best = r;
}
static int main9(void) { char a[4] = "ab", b[8] = "abcd"; struct pick9 p; longer9(&p, a, b); puts(p.best); return 0; }
// a flow through a pointer that the function computes
struct tok10 { const char *s; int n; };
struct list10 { struct tok10 t[4]; int n; };
static void add10(struct list10 *l, const char *s) { struct tok10 *t = &l->t[l->n++]; t->s = s; t->n = 1; }
static void put10(struct tok10 *t, int i, const char *s) { struct tok10 *e = t + i; e->s = s; }
static int main10(void) { char b[4] = "abc"; struct list10 l = {0}; add10(&l, b); add10(&l, b + 1); put10(l.t, 2, b + 2); printf("%s %s %s\n", l.t[0].s, l.t[1].s, l.t[2].s); return 0; }
// a flow into an object reached through a pointer member
struct tok11 { const char *s; };
struct parser11 { struct tok11 *cur; const char *src; };
static void set11(struct parser11 *p) { p->cur->s = p->src; }
static void set211(struct parser11 *p, const char *s) { p->cur->s = s; }
static int main11(void) { char b[4] = "abc"; struct tok11 t = {0}; struct parser11 p = { &t, b }; set11(&p); puts(t.s); set211(&p, b + 1); puts(t.s); return 0; }
// a local that a call of another flow wrote, in the search of a function's own flows
static void skip12(const char *s, const char **end) { while (*s == ' ') s++; *end = s; }
static void word12(const char *s, const char **out) { const char *e; skip12(s, &e); *out = e; }
static int main12(void) { char b[8] = "  abc"; const char *w; word12(b, &w); puts(w); return 0; }
int main(void) { return main1() | main2() | main3() | main4() | main5() | main6() | main7() | main8() | main9() | main10() | main11() | main12(); }
