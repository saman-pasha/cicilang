/* ... into an element of a local array */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
int main(void) { own struct sub *a[2] = {NULL, NULL}; { char w[4] = "abc"; own struct sub *s = mk(w); if (!s) return 1; a[0] = move(s); show(a[0]); } show(a[0]); return 0; }
