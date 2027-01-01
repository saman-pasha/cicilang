#include <stdio.h>
#include <stdlib.h>
static int u1(int n) { { int *t = malloc(4); *t = n; n += *t; void free(void *); free(t); } { int t[2] = {1, 2}; n += t[1]; } { void free(void *); int *t = malloc(4), *q = t; *q = 3; n += *t; free(q); } return n; }
static int u2(int n) { { extern int ext; n += ext; } { int ext = 1; n += ext; } { extern int ext; int *t = malloc(4); *t = ext; n += *t; free(t); } { int t = 2; n += t; } return n; }
static int u3(int n) { again: { int *t = malloc(4); *t = 1; int *q = t; n += *q; free(q); } if (n < 5) goto again; lab: int *t = malloc(4), z = 2; *t = z; int *q = t; n += *q; free(q); if (n < 9) goto lab; return n; }
static int u4(int n) { { static int *t; n += t == NULL; } { static int t; t++; n += t; } { int *t = malloc(4); *t = 4; int *q = t; n += *q; free(q); } return n; }
int ext = 6;
int main(void) { printf("%d %d", u1(1), u2(1)); printf(" %d %d %d\n", u3(1), u4(1), u4(1)); return 0; }
