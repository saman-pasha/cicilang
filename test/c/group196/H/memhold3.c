#include <stdio.h>
#include <stdlib.h>
typedef void (*cb)(void *ud, int ev);
struct sub { cb f; void *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static int bus_on(struct bus *b, cb f, void *ud) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->f = f; s->ud = ud; s->next = move(b->subs); b->subs = move(s); return 0; }
static void bus_emit(const struct bus *b, int ev) { for (const struct sub *s = b->subs; s; s = s->next) s->f(s->ud, ev); }
static void bus_free(struct bus *b) { while (b->subs) { own struct sub *s = move(b->subs); b->subs = move(s->next); free(s); } }
static void count(void *ud, int ev) { *(int *)ud += ev; } static void show(void *ud, int ev) { printf("%s%d ", (const char *)ud, ev); }
int main(void) { int n = 0; struct bus b = {0}; bus_on(&b, count, &n); bus_on(&b, show, "ev"); bus_emit(&b, 3); bus_emit(&b, 4); printf("%d\n", n); bus_free(&b); return 0; }
