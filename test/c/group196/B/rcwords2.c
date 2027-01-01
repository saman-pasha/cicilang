void ex(int, int);
int c1(int *p) { char c; return (c = 300) + nope; }
int c2(int *p) { float f; ex(1.5, nope); ex(f = 1, nope); return 1 / 0 + nope; }
int c3(int a) { ex(a = a, nope); ex(a == a, nope); return (!a == 3) + nope; }
int c4(int a) { ex(2147483647 + 1, nope); return a << 40 && nope; }
int c5(int a) { char s[2]; ex(s[5], nope); ex(!s, nope); ex(sizeof(s) / sizeof(a), nope); return s[3] + nope; }
int c6(int a) { char s[2]; ex(s[5], a.x); ex((a, 1), a.x); return (s ? 1 : 2) + (unsigned char)300 + a.x; }
int c7(int a) { unsigned u = -1; if (a = 1, nope) return 1; if ((a = 1) && nope) ; while (a = 2, nope); return u < 0 || nope; }
int c8(int a, short s) { s = 70000, nope; ex(s = 70000, nope); a && 2 && nope; return a || nope, 1; }
int d3(int a) { return (a & 1 == 2) + nope; }
int d4(int a) { return (!a == 3) + nope; }
int d5(int a) { return a & a == 1 && nope; }
int d6(int a) { return nope + (a & 1 == 2); }
int d7(int a) { return nope + (!a == 3); }
int d8(int a) { return nope || a && a || a << 1 + 1; }
