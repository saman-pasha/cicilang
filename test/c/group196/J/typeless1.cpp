int a1(int i) { x9 w, v; v = 3; return w; }
int a2(int i) { x9 w, v = 1; v = 3; return w; }
int a3(int i) { x9 w = 1, v; v = 3; return w; }
int a4(int i) { x9 w = 1, v = 2; v = 3; return w; }
int a5(int i) { x9 w, *v; v = 3; return w; }
int a6(int i) { x9 w, v[3]; v[1] = 3; return w; }
int a7(int i) { x9 w, v(3); v = 3; return w; }
int a8(int i) { x9 *w, v; v = 3; return w; }
int a9(int i) { x9 *w = 0, v = 3; v = 3; return w; }
int b1(int i) { x9 w, v{3}; v = 3; return w; }
int b2(int i) { x9 w(1), v; v = 3; return w; }
int b3(int i) { x9 w, v, u = 4; u = 3; return w; }
x9 g1, g2; int h1 = g2;
x9 g3, g4 = 1; int h2 = g4;
struct S { x9 m1, m2; int f() { return m2; } };
struct S2 { x9 m1, *m2 = 0; int f() { return m2; } };
int b5(int i) { static x9 w, v = 3; v = 1; }
int b6(int i) { const x9 w, v = 3; v = 1; }
int b7(int i) { extern x9 w, v; v = 1; }
