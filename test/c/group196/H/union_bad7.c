/* a parameter's union: freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
static void rel(struct val *v) { if (v->k) free(v->u.s); if (v->k == 1) { free(v->u.s); free(v->u.s); } v->k = 0; }
int main(void) { struct val v; v.k = 1; v.u.s = strdup("4"); rel(&v); return 0; }
