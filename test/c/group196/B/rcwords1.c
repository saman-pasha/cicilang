void ex(int, int); int a1(int *p) { return nope + (p > 1); }
int a2(int *p) { return (p > 1) + nope; }
int a3(int *p, const int *c) { p = c, nope; return 0; }
int a4(int *p, const int *c) { ex(nope, p = c); return 0; }
int a5(int *p, const int *c) { ex((p = c, 1), nope); ex(nope, 1 << 40); return 0; }
int a6(int *p, const int *c) { return nope ? p == 3 : (p = c, 2); }
int a7(int *p, const int *c) { if (nope) p = c; while (p == 3) nope(); return 0; }
int a8(int *p, const int *c) { return -nope + (1, 2) + (p > 3); }
int b1(int *p) { char c; return nope + (c = 300); }
int b2(int *p) { float f; ex(nope, 1.5); ex(nope, f = 1); return nope + 1 / 0; }
int b3(int a) { ex(nope, a = a); ex(nope, a == a); return nope + (a & 1 == 2) + (!a == 3); }
int b4(int a) { ex(nope, 2147483647 + 1); return nope && a & a == 1; }
int b5(int a) { char s[2]; ex(nope, s[5]); ex(nope, !s); ex(nope, sizeof(s) / sizeof(a)); return nope + s[3]; }
int b6(int a) { char s[2]; ex(a.x, s[5]); ex(a.x, (a, 1)); return a.x + (s ? 1 : 2) + (unsigned char)300; }
