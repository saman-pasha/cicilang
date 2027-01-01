/* ... in a record of a record */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; };
struct two { struct mat x, y; int k; };
int main(void) { struct two t = {0}; t.x.name = strdup("b"); t.y.name = strdup("c"); t = (struct two){{.n = 1}}; free(t.x.a); free(t.x.name); free(t.y.name); return 0; }
