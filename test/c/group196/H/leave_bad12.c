/* ... by a local pointer that has the name, which the caller gives another function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void fill(struct S *s) { free(s->a); s->a = strdup("x"); }
static int show(struct S *s) { return s->k; }
int main(int c, char **v) { (void)v; struct S s = {0}; show(&s); { void (*show)(struct S *) = c > 5 ? NULL : fill; show(&s); } return s.k; }
