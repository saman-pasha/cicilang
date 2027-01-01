#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct in { own char *a; }; struct out { struct in i; int k; };
static struct in *sub(struct out *o) tie o { return &o->i; }
int main(void) { struct out o = {{NULL}, 1}; struct in *s = sub(&o); s->a = strdup("abc"); return 0; }
