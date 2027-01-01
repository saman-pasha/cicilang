int g(int *); int c(void); void use(int);
int f1(int k) { int a; if (k) a = 1; return a; }
int f2(int k) { int a; if (k) ; else a = 1; return a; }
int f3(int k) { int a; if (k) a = 1; if (k > 1) return a; return 0; }
int f4(int k) { int a; while (k--) a = k; return a; }
int f5(int k) { int a; for (int i = 0; i < k; i++) a = i; return a; }
int f6(int k) { int a; switch (k) { case 1: a = 1; break; case 2: a = 2; } return a; }
int f7(int k) { int a; if (k) a = 1; if (k == 3) c(); return a; }
int f8(int k) { int a; if (k) { if (k > 2) a = 1; } return a; }
int f9(int k) { int a; g(&a); return a; }
int f10(int k) { int a, b; if (k && (a = c())) return a; return a; }
int f11(int k) { int a; if (k || (a = c())) use(a); return 0; }
int f12(void) { int a; int b = a; int e = b + a; return e; }
int f13(void) { int a; a += 1; int b; b++; int *p; *p = 3; int arr[3]; return arr[0]; }
int f14(int k) { int a; do { if (k) a = 1; } while (k--); return a; }
int f15(int k) { int a; if (k) a = 1; else return 0; return a; }
int f17(int k) { int a; while (1) { if (k) { a = 1; break; } k = c(); } return a; }
int f18(int k) { int a; int r = k ? (a = 1) : 2; return a + r; }
int f19(int k) { int a; use(k ? a : 1); (void)a; return sizeof(a); }
int f20(int k) { int a; if (k) a = 1; if (k) { use(1); } else { use(2); } return a; }
int f21(int k) { int a; if (k) a = 1; if (k == 2) return 1; return a; }
int f22(int k) { int a = a; return a; }
float f23(int k) { float x; struct S { int y; } s; if (k) x = 1; use(s.y); return x; }
int f24(int k) { int a; if (k) { a = 1; } else if (k == 2) { a = 2; } return a; }
int f25(int k) { int a; while (k) { use(a); a = 1; k--; } return 0; }
int f26(int k) { int a; if (!k) return a; if (k) { int b; use(b); b = 1; use(b); } return 0; }
