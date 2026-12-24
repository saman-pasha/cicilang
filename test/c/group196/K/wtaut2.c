int g(int);
int f1(int x) { int u; int r = x > 9 && x < 4; return r + u; }
int f2(int x, int w) { int u; if (x) u = 1; int r = x > 9 && x < 4; return r + u; }
int f3(int x) { for (int i = 0; i < 3; x++) g(x); return x > 9 && x < 4; }
int f4(int x, int y) { x == x; g(y) & g(x); return (x > 9 && x < 4) + (char)300; }
int f5(int x) { if (x > 5) x = x > 9 && x < 4; else f5(x); f5(x); return x > 7 && x < 1; }
void f6(const char *s, int x) { char c = 400; if (x > 5 && x < 3) c = s[(char)x]; g(c); f6(s, x); }
