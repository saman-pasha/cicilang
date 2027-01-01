#include <stdlib.h>
#include <string.h>
struct str { own char *s; };
int main(void) { own struct str *v = NULL; own struct str *t = malloc(sizeof *t); if (!t) return 1; v = move(t); free(v->s); free(v); return 0; }
