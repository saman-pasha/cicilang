#include <stdio.h>
#include <stdlib.h>
static int g1(void) { int t[3] = {1, 2, 3}, s = 0; { int *t = malloc(8); t[0] = 4; int *q = t; s += q[0]; free(q); } int *z = t; return s + z[2]; }
static int g2(void) { int s = 0; { int t[2] = {1, 2}; s += t[0]; { int t[2] = {5, 6}; s += t[1]; { int *t = malloc(8); t[0] = 4; int *q = t; s += q[0]; free(q); } } } return s; }
static int g3(int t[]) { int s = t[0]; { int *t = malloc(4); *t = 8; int *q = t; s += *q; free(q); } return s + t[1]; }
static int g4(int n) { int s = 0; for (int i = 0; i < n; i++) { int t[2] = {i, i}; s += t[1]; } int *t = malloc(4); *t = 2; int *q = t; s += *q; free(q); return s; }
static int g5(int n) { int s = 0; if (n) { char b[4] = "ab"; s += b[0]; } else { char *b = malloc(4); b[0] = 'x'; char *c = b; s += c[0]; free(c); } return s; }
int main(void) { int a[2] = {3, 4}; printf("%d %d %d %d %d %d\n", g1(), g2(), g3(a), g4(3), g5(0), g5(1)); return 0; }
