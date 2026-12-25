/* ... given back */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static own struct sub *pass(own struct sub *s) { return move(s); }
int main(void) { own struct sub *t = NULL; { char w[4] = "abc"; own struct sub *s = mk(w); t = pass(move(s)); show(t); } show(t); sfree(move(t)); return 0; }
