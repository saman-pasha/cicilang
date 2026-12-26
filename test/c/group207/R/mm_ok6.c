#include <stdio.h>
#include <stdlib.h>
typedef struct { own int *v; int n; } vec;
static int *at(vec *s, int i) tie s { return &s->v[i]; }
static int t1(int n) { { int t = n; int *q = &t; n += *q; } { own int *t = malloc(4); *t = 3; { int *p tie t = t; n += *p; } free(t); } { int *q = malloc(4); *q = 2; int *u = q; n += *u; free(u); } return n; }
static int t2(int n) { { vec s = {malloc(8), 2}; s.v[0] = n; s.v[1] = 4; { int *p tie s = at(&s, 1); n += *p; } free(s.v); } { vec s = {malloc(4), 1}; s.v[0] = 7; { int *p tie s = at(&s, 0); n += *p; } free(s.v); } { int t[1] = {1}; n += t[0]; } { int *t = malloc(4); *t = 2; int *q = t; n += *q; free(q); } return n; }
int main(void) { printf("%d %d\n", t1(1), t2(2)); return 0; }
