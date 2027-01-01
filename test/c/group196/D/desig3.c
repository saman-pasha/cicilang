struct P { int a, b; }; struct Q { struct P p; int c; }; union U { int u; float f; };
void f(void) { struct P g1 = { .q = 1 }; struct P g2 = { 1, .q = 2 }; struct Q g3 = { .p = { .z = 1 } }; }
void f2(void) { struct Q g4 = { .p.z = 1 }; }
void f3(void) { struct P g5[2] = { [1].z = 3 }; union U g6 = { .w = 1 }; }
void f4(void) { int g7[2] = { .a = 1 }; }
void f5(void) { int g8 = { .a = 1 }; }
void f6(void) { struct P g9 = { [0] = 1 }; }
void f7(void) { struct { int k; union { int m; }; } ga = { .m = 1, .n = 2 }; static struct P s = { .y = 1 }; (void) (struct P){ .y = 1 }; }
