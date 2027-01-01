/* ... in an element of an array in a block */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
struct tab { own struct sub *b[4]; };
int main(void) { own struct tab *t = calloc(1, sizeof *t); if (!t) return 1; { char w[4] = "abc"; t->b[1] = mk(w); show(t->b[1]); } show(t->b[1]); free(t); return 0; }
