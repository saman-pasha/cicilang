/* a store through a local pointer into a static table */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { const char *p; }; static struct S tab[2]; static void put(int i, const struct S *s) { struct S *t = &tab[i]; t->p = s->p; }
static void f(void) { char b[4] = "abc"; struct S s = {b}; put(1, &s); } int main(void) { f(); puts(tab[1].p); return 0; }
