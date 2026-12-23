struct S { int a; int f() { return a; } virtual int g() { return a + 1; } }; struct T : S { int b; };
typedef int (S::*PF)(); typedef int (T::*TF)(); typedef int S::*PD;
int k1(int a, int b, int c, int d, int e, PF p, int z); int k2(int a, PF p, PD q, int z); PF r1(int a); int k3(int a, int b, int c, int d, TF p, TF q); int v(int n, ...);
extern "C" int printf(const char *, ...);
static S s; int k1(int a, int b, int c, int d, int e, PF p, int z) { s.a = 10; return p ? (s.*p)() * 100 + z + a + b + c + d + e : -1; } int k2(int a, PF p, PD q, int z) { s.*q = 9; return (s.*p)() * 100 + z + a; } PF r1(int a) { if (a == 2) return nullptr; return a ? &S::f : &S::g; }
int k3(int a, int b, int c, int d, TF p, TF q) { T t; t.a = 4; return (t.*p)() * 10 + (q == nullptr) + a + b + c + d; } int v(int n, ...) { __builtin_va_list ap; __builtin_va_start(ap, n); int t = 0; for (int i = 0; i < n; i++) t += __builtin_va_arg(ap, int); PF p = __builtin_va_arg(ap, PF); s.a = 3; t += (s.*p)() * 100; t += __builtin_va_arg(ap, int); return t; }
int main() { T t; t.a = 5; t.b = 6; printf("%d %d %d %d %d %d %d %d\n", k1(1, 2, 3, 4, 5, &S::f, 7), k2(1, &S::g, &S::a, 3), (t.*r1(1))(), (t.*r1(0))(), r1(2) == nullptr, k3(1, 2, 3, 4, &S::f, nullptr), k1(1, 2, 3, 4, 5, nullptr, 7), v(5, 1, 2, 3, 4, 5, &S::g, 8)); }
