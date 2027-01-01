#include <stdio.h>
#include <stdlib.h>
static int t;   // the file's own
static int s1(int n) { int r = 0; { int *t = malloc(4); *t = n; int *q = t; r += *q; free(q); } { static int t; t++; r += t; } return r; }
static int s2(int n) { { int *t = malloc(4); *t = n; int *q = t; n += *q; free(q); } t = n; t++; return n + t; }
static int s3(int n) { for (int i = 0; i < 2; i++) { int *p = malloc(4); *p = i; { int *q = p; n += *q; free(q); } } for (int p = 0; p < 2; p++) n += p; int *p = &n; p++; return n; }
static int s4(int n) { switch (n) { case 1: { int a[2] = {1, 2}; n += a[1]; break; } case 2: { int *a = malloc(8), *b = a; b[1] = 2; n += a[1]; free(b); break; } default: { int a = 4; int *b = &a; b++; n += a; } } return n; }
static int s5(int n) { { int *t = malloc(4); if (!t) return -1; *t = 1; n += *t; free(t); } { int *t = NULL; n += t == NULL; } { int *t = malloc(4); int *u = t; if (!u) return -1; *u = 5; n += *u; free(u); } return n; }
int main(void) { printf("%d %d %d %d %d %d %d\n", s1(3), s1(4), s2(5), s3(1), s4(1), s4(2), s4(3)); printf("%d %d\n", s5(1), t); return 0; }
