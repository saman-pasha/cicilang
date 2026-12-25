#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wint-conversion"
int *p = 3;
int f(int *q) { return q; }
#pragma GCC diagnostic warning "-Wint-conversion"
int g(int *q) { int a = q; a = q; return f(a); }
#pragma GCC diagnostic warning "-Wreturn-mismatch"
int h(int c) { if (c) return; return 1; }
void h1(int c) { if (c) return 3; }
#pragma GCC diagnostic warning "-Wimplicit-function-declaration"
int u(void) { return undecl(3) + undecl2(4) + undecl(5); }
#pragma GCC diagnostic warning "-Wimplicit-int"
k1(void) { return 3; }
#pragma GCC diagnostic warning "-Wincompatible-pointer-types"
float *fl(int *q) { float *r = q; return q; }
void (*fp)(int) = u;
