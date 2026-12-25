/* an element's field of a const object */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(const struct st *s, int i) { free(s->v[i].name); }
int main(void) { struct st s = {{{1, strdup("x")}}, 1}; f(&s, 0); return 0; }
