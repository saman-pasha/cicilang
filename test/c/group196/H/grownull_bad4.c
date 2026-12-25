#include <stdlib.h>
#include <string.h>
struct str { own char *s; };
struct l { own struct str *v; int n; };
static void mk(struct l *l) { own struct str *t = malloc(sizeof *t); if (t) { free(l->v); l->v = move(t); } }
int main(void) { return 0; }
