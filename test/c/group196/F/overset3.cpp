extern "C" int printf(const char *, ...);
template <class T> T h(T a) { return a * 2; } namespace n { template <class T> T h(T a) { return a * 3; } template <class T> T k(T a) { return a * 4; } int s(int) { return 5; } } int s(int) { return 6; } int s(long) { return 7; }
typedef int (*FP)(int); int ap(FP f) { return f(1); }
FP a = h, b = n::h, c = &n::k, d = n::s, e = ::s, f = ::h;
int main() { FP p = n::h, q = ::h, r = n::s; printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", a(1), b(1), c(1), d(1), e(1), f(1), p(1), q(1), r(1), ap(n::h), ap(::h), ap(n::s)); }
