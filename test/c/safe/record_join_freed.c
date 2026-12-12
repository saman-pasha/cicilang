/* a record's slot holds new memory's pointer on one road: a read after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(int c, char **v) { (void)v; struct tok t; char *a = strdup("a"); if (!a) return 1; if (c > 1) t.s = a; else t.s = "lit"; t.n = 1; free(a); printf("%s\n", t.s); return 0; }
