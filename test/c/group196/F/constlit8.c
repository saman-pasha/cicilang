typedef const int CI; typedef unsigned char uc; typedef const uc cuc; typedef cuc cuc2;
CI x = 3.5; const CI y = 1e20; cuc z = 1000; cuc2 zz = 1000;
int f(const int a) { return a; } int g(CI a, cuc b, const uc c) { return a + b + c; }
CI h(int k) { if (k) return 3.5; return 1e20; }
struct S { cuc a; CI b; };
int main() { f(1e20); g(1e20, 1000, 1000.5); g(2.5, 1000L, 3); struct S s = {1000, 2.5}; cuc loc = 1000, *lp = &loc; cuc *p = (int *) 0; return z + s.a + h(1); }
