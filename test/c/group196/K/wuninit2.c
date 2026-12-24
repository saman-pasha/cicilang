int c(void); void abort(void) __attribute__((noreturn)); void rd(const int *); void wr(int *); void rdv(const void *);
int a1(int k) { int a; if (k) a = 1; else abort(); return a; }
int a2(int k) { int a; if (k) a = 1; if (k > 1) abort(); return a; }
int a3(int k) { int a; rd(&a); return a; }
int a4(int k) { int a, *p = &a; return *p + k; }
int a5(int k) { int r; for (;;) { if (c()) { r = 1; break; } if (k) { r = 2; break; } } return r; }
int a6(int k) { int r; for (int i = 0; i < 3; i++) { int t; if (i == k) t = 1; r = t; } return r; }
int a7(int k) { int a; if (k == 1) a = 1; else if (k == 2) a = 2; else a = 3; return a; }
int a8(int k) { int a; if (k == 1) { if (c()) a = 1; else a = 2; } else { if (c()) a = 1; } return a; }
int a9(int k) { int a; if (k) { int b; if (c()) b = 1; a = b; } else a = 0; return a; }
int b1(int k) { int a; switch (k) { case 1: a = 1; break; default: a = 2; } return a; }
int b2(int k) { int a; switch (k) { case 1: return a; case 2: a = 1; } return 0; }
int b3(int k) { int a; if (!k) a = 1; return a; }
int b4(int k) { int a; if (k) { a = 1; } if (!a) return 1; return a; }
int b5(int k, int m) { int a; if (k) a = 1; if (m) { if (k) return a; c(); } else c(); return a; }
int b6(int k) { int a; if (k && c() && (a = c())) return 1; return a; }
int b7(int k) { int a; if (0) a = 1; if (1) return a; return 0; }
int b8(int k) { int a, b; a = b = k; return a + b; }
int b9(int k) { volatile int a; char *s; unsigned long n = sizeof(*s); return a + (int)n; }
int d1(int k) { int a; while (k) { if (c()) continue; a = 1; k--; } return a; }
int d2(int k) { double x; double y = x * 2; return (int)y + k; }
int d3(int k) { int a; { int a; a = 1; k += a; } return a; }
int d4(int k) { int a; do { a = c(); } while (a < k); return a; }
int d5(int k) { int a; if (k) { do { a = c(); } while (a < k); } return a; }
int d6(int k) { int x; return (k > 1 || (x = 2)) ? x : 0; }
