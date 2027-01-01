/* a parameter's union: freed on every road, no whole object */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
static void rel(struct val *v) { free(v->u.s); }
int main(void) { struct val v; v.k = 1; v.u.s = strdup("4"); rel(&v); return 0; }
