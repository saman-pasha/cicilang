/* ... into a record that the function returns */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static struct bus mkb(void) { struct bus b = {0}; char w[4] = "abc"; own struct sub *s = calloc(1, sizeof *s); if (!s) return b; s->ud = w; b.subs = move(s); return b; }
int main(void) { struct bus b = mkb(); if (b.subs) puts(b.subs->ud); sfree(move(b.subs)); return 0; }
