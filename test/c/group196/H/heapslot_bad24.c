/* an element that holds memory, an array handed to nobody, the array given to another name and freed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); own struct S *w = v; free(w); return 0; }
