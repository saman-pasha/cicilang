#include <stdio.h>
typedef struct { short a : 5, b : 6; int : 0; char c; } B0; typedef struct { int a; int : 4; int b; } B1;
B0 mk(int a) { B0 x = {1, 2, a}; return x; } B0 g = {1, 2, 3}; static B1 h = {4, 5};
int main(void) { B1 y = {6, 7}; int k = 8; B1 z = {k, k + 1}; B0 w = mk(9); printf("%d %d %d %d %d %d %d %d %d\n", w.a, w.b, w.c, g.c, h.b, y.b, z.b, z.a, (int)sizeof(B1)); return 0; }
