/* freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
int main(void) { struct val v; v.k = 1; v.u.s = strdup("4"); free(v.u.s); free(v.u.s); return 0; }
