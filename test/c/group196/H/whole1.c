/* a struct with own fields stored and read whole through a pointer */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static struct S mk(const char *t) { struct S s = {0}; s.a = strdup(t); s.b = "mk"; return s; }
static void set(struct S *s, struct S v) { free(s->a); *s = v; }
static void renew(struct S *s) { struct S t = {0}; t.a = strdup("renew"); t.k = s->k + 1; free(s->a); *s = t; }
static void empty(struct S *s) { free(s->a); s[0] = (struct S){ .k = 3 }; }
static own struct S *neu(int k) { own struct S *h = malloc(sizeof *h); if (!h) abort(); *h = (struct S){ .k = k, .a = strdup("neu") }; return h; }
static struct S unbox(own struct S *h) { struct S t = *h; free(h); return t; }
static struct S out(own struct S *h) { struct S t = {0}; t = *h; free(h); return t; }
static void eat(struct S s) { printf("eat %s\n", s.a ? s.a : "-"); free(s.a); }
static void show(const struct S *s) { printf("%s %s %d\n", s->a ? s->a : "-", s->b ? s->b : "-", s->k); }
int main(void) {
    struct S s = {0}; set(&s, mk("one")); show(&s); renew(&s); show(&s); empty(&s); show(&s); s.a = strdup("two"); set(&s, mk("three")); show(&s);
    own struct S *h = neu(5); show(h); struct S t = unbox(move(h)); show(&t); own struct S *g = calloc(1, sizeof *g); if (!g) abort(); *g = t; show(g); eat(*g); *g = mk("four"); show(g); struct S u = out(move(g)); show(&u);
    struct S v; memcpy(&v, &u, sizeof v); show(&v); struct S *q = &s; free(q->a); *q = v; show(q); free(s.a); return 0;
}
