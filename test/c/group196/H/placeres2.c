// ... a pointer read out of a member, and an element of what a member points to, are no part of the parameter's object (1.6.214)
#include <stdio.h>
#include <stdlib.h>
struct in { int k; char t[8]; };
struct box { const char *name; struct in *kids; };
static const char *name(struct box *b) { return b->name; }
static char *kid(struct box *b, int n) { return b->kids[n].t; }
static struct in some[2];
int main(void) { struct box *b = malloc(sizeof *b); if (!b) return 1; b->name = "box"; b->kids = some; const char *s = name(b); char *t = kid(b, 1); t[0] = 'x'; free(b); printf("%s %c %c\n", s, t[0], some[1].t[0]); return 0; }
