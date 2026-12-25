/* two members given by two functions, one of them dead */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
struct two { const char *a, *b; };
static void seta(struct two *t, const char *u) { t->a = u; }
static void setb(struct two *t, const char *u) { t->b = u; }
static void say(const struct two *t) { printf("%s %s\n", t->a, t->b); }
int main(void) { own struct two *t = calloc(1, sizeof *t); if (!t) return 1; char x[4] = "out"; { char w[4] = "in"; seta(t, w); setb(t, x); say(t); } say(t); free(t); return 0; }
