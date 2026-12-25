#include <stdlib.h>
#include <string.h>
struct str { own char *s; };
struct l { own struct str *v; int n; };
static struct l mk(void) { struct l l = {0}; own struct str *t = malloc(sizeof *t); if (t) l.v = move(t); return l; }
int main(void) { struct l v = mk(); if (v.v) free(v.v->s); free(v.v); return 0; }
