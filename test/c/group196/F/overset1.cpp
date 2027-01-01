extern "C" int printf(const char *, ...);
int g(int a) { return a + 1; } int g(double a) { return 40; } template <class T> T h(T a) { return a * 2; } namespace n { int g(int) { return 9; } int g(long) { return 10; } }
struct S { int (*f)(int); int k; }; typedef int (*FP)(int); struct U { FP f = g; FP q = h; };
int main() { int (*a)(int) = g; int (*b)(int) = h; printf("%d %d\n", a(1), b(2)); 
 int (*t[])(int) = { g, h, n::g, &g }; printf("%d %d %d %d\n", t[0](1), t[1](2), t[2](1), t[3](3)); 
 S s = { g, 1 }; S s2[2] = { { h, 2 }, { n::g, 3 } }; printf("%d %d %d\n", s.f(1), s2[0].f(2), s2[1].f(2));
 U u; printf("%d %d\n", u.f(1), u.q(1)); static FP x = g; static FP y[2] = { g, h }; static S z = { g, 4 }; printf("%d %d %d\n", x(1), y[1](2), z.f(3));
 { FP x{g}; FP y(g); printf("%d %d\n", x(1), y(2)); }
}
