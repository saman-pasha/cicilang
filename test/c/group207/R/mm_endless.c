void w(void);
int k1(int a) { const int one = 1; while (one) a++; }
int k2(int a) { const int z = 0; while (!z) { a++; if (a > 3) return a; } }
int k3(int a) { const int z = 0; while (z) a++; }
int k4(int a) { const int one = 1; do { w(); } while (one); }
int k5(int a) { for (const int on = 1; on;) w(); }
int k6(int a) { const int one = 1; for (; one;) { if (a++ > 9) break; } }
int k7(int a) { const int one = 1; while (one) { w(); } w(); }
int k8(int a) { const int one = 1; if (a) while (one == 1) w(); else return 2; }
int k9(int a) { const int one = a; while (one) w(); }
int k10(int a) { static const int one = 1; { while (one) w(); } }
int main(void) { return 0; }
int m1(int a) { if (1) return a; }
int m2(int a) { const int one = 1; if (one) return a; }
int m3(int a) { const int z = 0; if (z) w(); else return a; }
int m4(int a) { if (0) w(); }
int m5(int a) { const int one = 1; { int one = a; while (one) w(); } }
int m6(int a) { const int one = 1; for (int one = a; one;) w(); }
int m7(int a) { const int k = 2; switch (k) { case 2: return 1; } }
int m8(int a) { while (a || 1) w(); }
int m9(int a) { if (a) return 1; else if (1) return 2; }
int n1(int a) { const int k = 2; switch (k) { case 1: return 1; case 2: break; } }
int n2(int a) { switch (2) { case 1: w(); break; case 2: return 1; } }
int n3(int a) { const int k = 2; switch (k) { case 1: return 1; case 3: return 3; } }
int n4(int a) { if (1) { l: return a; } goto l; }
int n5(int a) { if (0) { l: return a; } goto l; }
int n6(int a) { const double d = 1; while (d) w(); }
int n7(int a) { for (;;) { if (1) break; } }
int n8(int a) { const int one = 1, two = one + 1; do w(); while (two == 2); }
int n9(int a) { volatile const int v = 1; while (v) w(); }
int o1(int a) { const char b = 5; while (b) w(); }
int o2(int a) { if (sizeof(int) == 4) return 1; }
int o3(int a) { if (a) { if (1) return 1; } else return 2; }
