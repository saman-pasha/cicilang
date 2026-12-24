/* leaked on an early return */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
int main(int c, char **a) { (void)a; struct val v; v.k = 1; v.u.s = strdup("4"); if (c > 0) return 1; free(v.u.s); return 0; }
