/* a field handed by its address may hold new memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void put(char **p) { free(*p); *p = strdup("p"); }
static void puta(struct S *s) { put(&s->a); }
int main(void) { struct S s = {0}; puta(&s); return s.k; }
