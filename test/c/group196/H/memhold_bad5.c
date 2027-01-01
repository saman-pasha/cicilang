/* ... into an own array of static storage */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static own struct sub *g[1];
static void mk(void) { char w[4] = "abc"; own struct sub *s = calloc(1, sizeof *s); if (!s) return; s->ud = w; free(g[0]); g[0] = move(s); }
int main(void) { mk(); if (g[0]) puts(g[0]->ud); return 0; }
