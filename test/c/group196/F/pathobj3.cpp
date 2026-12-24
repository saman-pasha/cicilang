extern "C" int printf(const char *, ...);
int fn(int a) { return a; } int g(int a) { return a + 1; } int g(double a) { return 40; } template <class T> T h(T a) { return a * 2; } extern "C" int cfn(int a) { return a + 7; }
namespace n { int fn(int a) { return a + 100; } int k(int a) { return a + 200; } int k(long) { return 5; } namespace m { int z(int a) { return a - 1; } } }
int (*fp)(int) = ::fn; int (*fp1)(int) = &::fn; int (*fp2)(int) = n::fn; int (*fp3)(int) = &n::k; int (*fp4)(int) = ::g; int (*fp5)(double) = &::g; int (*fp6)(int) = ::h; int (*fp7)(int) = ::cfn; int (*fp8)(int) = ::n::m::z; int (*tab[])(int) = { ::fn, n::fn, ::g, &::cfn };
int ap(int (*f)(int), int a) { return f(a); } struct S { int fn(int a) { return ::fn(a) + ap(::fn, 1) + ap(&n::fn, 2); } int (*q)(int) = ::fn; };
int main() { printf("%d %d %d %d %d %d %d %d %d\n", fp(1), fp1(2), fp2(3), fp3(4), fp4(5), fp5(6), fp6(7), fp7(8), fp8(9)); for (auto f : tab) printf("%d ", f(1)); S s; printf("%d %d\n", s.fn(3), s.q(4)); int (&r)(int) = ::fn; int (*l)(int); l = ::g; auto a = ::fn; auto b = &n::m::z; printf("%d %d %d %d \n", r(5), l(6), a(7), b(8)); static int (*st)(int) = ::fn; printf("%d\n", (*st)(9)); }
