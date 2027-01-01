#include <stdlib.h>
#include <string.h>
struct str { own char *s; };
int main(int c, char **a) { own struct str *v = NULL; own struct str *t = malloc(sizeof *t); if (!t) return 1; v = move(t); if (c > 1) v->s = strdup("a"); free(v->s); free(v); return 0; }
