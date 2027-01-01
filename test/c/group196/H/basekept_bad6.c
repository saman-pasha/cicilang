/* the field of the one struct that a pointer names, freed again by the struct's name */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
int main(int c, char **z) { struct s v = {strdup("k"), 1}, w = {strdup("m"), 1}; struct s *q = &v; free(q->a); q = &w; puts(q->a); free(v.a); free(w.a); return 0; }
