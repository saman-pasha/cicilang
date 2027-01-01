/* an own pointer's object by a second pointer that a record keeps, its field freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
struct reg { struct s *cur; };
struct hold { own struct s *p; };
int main(void) { own struct s *p = calloc(1, sizeof *p); if (!p) return 1; p->a = strdup("x"); struct reg r; r.cur = p; free(p->a); free(r.cur->a); free(p); return 0; }
