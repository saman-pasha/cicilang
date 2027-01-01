// (1.6.218) ... in nested blocks
double half(double x) { return x / 2; }
int f(void) { double half(); { double half(); return half(3) + half(4); } }
int g(void) { int z(int); { int z(); return z(1.5); } }
int g2(void) { int z2(); { int z2(int); return z2(1.5); } }
