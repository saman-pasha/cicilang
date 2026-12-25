static const int gz = 0;
int h1(int a) { int r = gz && (1 << 40); return r; }
int h2(int a) { const int z = 0; int r = 0; if (z) r = 1 << 40; return r; }
int h3(int a) { const int z = 0; int r = 0; r = z ? 1 << 40 : 2; return r; }
int h4(int a) { const int z = 0; int r = 0; r += z && 1 << 40; return r; }
int h5(int a) { const int z = 0; int r = 0; r = a + (z && (1 << 40)); return r; }
int h6(int a) { const int z = 0; return z && (1 << 40); }
int h7(int a) { const int z = 0; while (z) a += 1 << 40; return a; }
int h8(int a) { static const int z = 0; if (z) a += 1 << 40; return a; }
int h9(int a) { const int z = 0; { int q = z && (1 << 40); a += q; } return a; }
int k1(int a, int z) { if (z) a += 1 << 40; { const int z = 0; if (z) a += 1 << 41; } if (z) a += 1 << 42; return a; }
int k2(int a) { const int z = 0; { int z = a; if (z) a += 1 << 40; } if (z) a += 1 << 41; return a; }
int k3(int a) { const int z = a; if (z) a += 1 << 40; volatile const int v = 0; if (v) a += 1 << 41; return a; }
int k4(int a) { const int one = 1, two = one + 1; if (two == 2) a++; else a += 1 << 40; if (!one) a += 1 << 41; return a; }
int k6(int a) { const int z = 0; char c = z ? 1000 : 3; char d = z ? 3 : 1000; return c + d; }
int k7(int a) { const unsigned char u = 256 - 1; if (u != 255) a += 1 << 40; for (; !u;) a += 1 << 41; return (u == 255) ? a : 1 << 42; }
int main(void) { return h1(1) + k1(0, 0) + k2(0) + k4(0) * 0 + k7(0) - 0 && 0; }
