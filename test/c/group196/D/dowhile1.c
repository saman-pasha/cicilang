int a(int x) { do if (x) x++; else x--; while (x); do for (;;) break; while (0); do while (x) x--; while (x); return x; }
int b(int x) { do if (x) x++; return x; }
int c(int x) { do ; x = undecl1; return x; }
int d(int x) { do for (;;) x++; x = undecl2; return x; }
int e(int x) { do { if (x) { x++; } } if (x) return 2; return x; }
int f(int x) { do do x++; while (x); return x; }
int g(int x) { do do x++; while (x); while (x); return undecl3; }
int h(int x) { if (x) do x++; else x--; return x; }
