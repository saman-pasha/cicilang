extern "C" int printf(const char *, ...);
int v = 4; namespace n { int w = 5; int v = 6; } typedef int I;
struct S { int v; int m(); static int st; int k() { int *p = &::v; return *p + v + n::w + n::v + ::S::st; } S(int a) : v(::v + a) {} S() : v(::n::v) {} };
int S::m() { return ::v * 10 + v; } int S::st = 100;
template <class T> T t(T a) { T *p = &::v; ::v++; return *p + a + n::w; }
enum E { v2 = 3 }; int fn(int a) { return a; } int (*fp)(int) = ::fn; extern int ext; thread_local int tl = 8; static const int cc = 9; volatile int vv = 10; int &rf = v; int arr2[2][2] = { { 1, 2 }, { 3, 4 } };
int main() { S s(1), s2; printf("%d %d %d %d\n", s.k(), s.m(), s2.v, t(2)); int *q = &::rf; *q = 50; printf("%d %d %d %d %d %d %d\n", ::v, ::v2, ::fn(3), ::fp(4), ::tl, ::cc, ::vv); ::tl = 3; ::vv += 2; ::arr2[1][1]++; printf("%d %d %d %d %d\n", tl, vv, arr2[1][1], ::ext, (int)sizeof(::arr2)); auto l = [] { return ::v + n::w; }; auto l2 = [&] { ::v = 7; int *z = &::n::w; return *z; }; printf("%d %d %d\n", l(), l2(), ::v); for (::v = 0; ::v < 3; ::v++) ; printf("%d\n", v); int a[::cc]; printf("%d\n", (int)sizeof a); switch (9) { case ::cc: printf("yes\n"); } }
int ext = 77;
