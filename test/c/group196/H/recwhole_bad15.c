/* a local whose address a record keeps, its field freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
struct reg { struct s *cur; };
struct hold { own struct s *p; };
int main(void) { struct s t = {strdup("x"), 1}; struct reg r; r.cur = &t; free(t.a); free(r.cur->a); return 0; }
