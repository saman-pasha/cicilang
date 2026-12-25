/* a parameter that a literal stores into new memory or into the caller's object, as a store into the member does: a bus of subscribers */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ev { int kind; own char *text; };
struct sub { int id, kind; void (*fn)(void *, const struct ev *); void *ctx; own struct sub *next; };
struct bus { own struct sub *subs; own struct ev *q; int n, cap, ids; };
static int on(struct bus *b, int kind, void (*fn)(void *, const struct ev *), void *ctx) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; *s = (struct sub){++b->ids, kind, fn, ctx, move(b->subs)}; int id = s->id; b->subs = move(s); return id; }
static void off(struct bus *b, int id) { if (b->subs && b->subs->id == id) { own struct sub *s = move(b->subs); b->subs = move(s->next); free(s); return; } for (struct sub *s = b->subs; s; s = s->next) if (s->next && s->next->id == id) { own struct sub *d = move(s->next); s->next = move(d->next); free(d); return; } }
static int post(struct bus *b, int kind, const char *text) { if (b->n == b->cap) { int c = b->cap ? b->cap * 2 : 4; own struct ev *t = realloc(b->q, c * sizeof *t); if (!t) return -1; b->q = move(t); b->cap = c; } b->q[b->n].kind = kind; b->q[b->n++].text = strdup(text); return 0; }
static void pump(struct bus *b) { for (int i = 0; i < b->n; i++) { struct ev e = move(b->q[i]); for (struct sub *s = b->subs; s; s = s->next) if (s->kind == e.kind) s->fn(s->ctx, &e); free(e.text); } b->n = 0; }
static void bus_free(struct bus *b) { for (int i = 0; i < b->n; i++) free(b->q[i].text); free(b->q); b->q = NULL; while (b->subs) { own struct sub *s = move(b->subs); b->subs = move(s->next); free(s); } }
static void say(void *ctx, const struct ev *e) { printf("%s:%s ", (const char *)ctx, e->text); }
struct pt { int k; const char *s; own char *o; };
static void init(struct pt *l, const char *s) { *l = (struct pt){1, s, NULL}; }
static void init2(struct pt *l, const char *s) { *l = (struct pt){.s = s, .k = 2}; }
static void count(void *ctx, const struct ev *e) { *(int *)ctx += (int)strlen(e->text); }
int main(void) { struct bus b = {0}; int total = 0; static char who[] = "A"; int a = on(&b, 1, say, who); on(&b, 1, count, &total); int c = on(&b, 2, count, &total); post(&b, 1, "hi"); post(&b, 2, "there"); pump(&b); off(&b, a); off(&b, c); post(&b, 1, "more"); post(&b, 2, "gone"); pump(&b); post(&b, 1, "left"); printf("%d\n", total); bus_free(&b); struct pt p; init(&p, "lit"); puts(p.s); const char *t = "two"; init2(&p, t); printf("%d%s\n", p.k, p.s); return 0; }
