/* an enumeration that a type name defines is one of its block, and each block defines its own (1.6.209) */
int g1(void) { int r = sizeof(enum K { L = 2 }); return r; }
int g2(void) { int r = sizeof(enum K { L = 2 }); enum K { L = 3 }; return r; }
int g3(void) { { (void)sizeof(enum K { L = 2 }); } (void)sizeof(enum K { L = 2 }); int L = 3; return L; }
int g4(int a) { switch (a) { case 1: (void)sizeof(enum K { L = 2 }); break; default: { (void)sizeof(enum K { L = 2 }); enum K v = 7; return v; } } return L; }
int main(void) { return g1() + g2() + g3(); }
