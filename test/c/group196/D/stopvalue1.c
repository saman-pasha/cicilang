/* a `;' that is missing after an expression that is an error of its own: clang asks none after a name that nothing declares, and leaves out what follows (1.6.214) */
struct p { int v; } s9;
int g0(int a) { int *q; q = 1 a; return a; }
int g1(int a) { int *q; q = 1.5 a; return a; }
int g2(int a) { nn1 = 1 a; return a; }
int g3(int a) { nn2 = 1 a b; return a; }
int g4(int a) { a = nn3 + 1 a; return a; }
int g5(int a) { nn5 = 1 a; nn6 = 2 a; return a; }
int g6(int a) { a = nn7(1) a; return a; }
int g7(int a) { return nn9 a; }
int g8(int a) { int *q = 1 a; return a; }
int g9(int a) { do a++; while (nnb) a--; return a; }
int h0(int a) { s9.w = 1 a; return a; }
int h1(int a) { if (a) nn8 = 1 a; else a = 2; return a; }
int h2(int a) { nna = 1 { a = 3; } return a; }
int h3(int a) { nnc = 1 if (a) a = 3; return a; }
int h4(int a) { nnd = 1 }
int h5(int a) { return nne }
