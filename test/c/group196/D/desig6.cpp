struct P { int a, b; }; struct Q { struct P p; int c; }; union U { int u; float f; };
struct P g2 = { 1, .b = 2 }; struct Q g4 = { .p.a = 1 }; struct P g5[2] = { [1].a = 3 }; P g6 = { .bb = 1 }; const P g7 = { .abb = 3 };
int main() { P l = { .b = 2 }; Q m = { .p = { .b = 1 } }; return l.a + m.c; }
