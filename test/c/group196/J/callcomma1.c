/* 1.6.214: two arguments of a call with no comma between them: clang stops at the second, and reads the statement's rest */
int g(int, int);
int f1(int a, int b) { g(a b); return zz1; }
int f2(int a, int b) { return g(a 1); }
int f3(int a, int b) { if (g(a b)) return 1; return zz3; }
int f4(int a, int b) { return g(1, a b); }
int f5(int *a, int b) { b = g(a[1] b); return zz5; }
int f6(int a, int b) { return g(1 b); }
int f7(int a, int b) { g(a+1 b); return zz7; }
int f8(int a, int b) { b = g(a b) + 1; return zz8; }
