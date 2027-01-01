#include <stdio.h>
struct P { int a, b; }; struct Q { struct P p; int c; }; union U { int u; float f; };
struct P g1 = { .q = 1 }; struct P g2 = { 1, .q = 2 }; struct Q g3 = { .p = { .z = 1 } }; struct Q g4 = { .p.z = 1 }; struct P g5[2] = { [1].z = 3 }; union U g6 = { .w = 1 }; int g7[2] = { .a = 1 }; int g8 = { .a = 1 };
struct P g9 = { [0] = 1 }; struct { int k; union { int m; }; } ga = { .m = 1, .n = 2 };
