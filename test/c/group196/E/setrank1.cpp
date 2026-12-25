extern "C" int printf(const char *, ...);
struct N {}; struct M : N {}; struct I { I(int) {} };
int p1(N, int) { return 1; } template<class T> int p1(T, double) { return 2; }
int p2(int, int) { return 1; } template<class T> int p2(int, T *) { return 2; } template<class T> int p2(T, double) { return 3; }
int p3(const char *) { return 1; } template<class T> int p3(const T *) { return 2; }
int p4(long) { return 1; } template<class T> int p4(T, int = 0) { return 2; }
int p5(I, int) { return 1; } template<class T> int p5(I, T) { return 2; } 
int p6(const N &) { return 1; } template<class T> int p6(T &) { return 2; } int p7(N) { return 1; } template<class T> int p7(const T &) { return 2; } int p8(N *) { return 1; } template<class T> int p8(T *) { return 2; }
int p9(int, char) { return 1; } template<class T> int p9(int, T) { return 2; }
struct S { int m(N, int) { return 1; } template<class T> int m(T, double) { return 2; } S(N, int) : k(1) {} template<class T> S(T, double) : k(2) {} int k; int c(const char *) { return 1; } template<class T> int c(T) { return 2; } static int s(long) { return 1; } template<class T> static int s(T) { return 2; } int operator()(N, int) { return 1; } template<class T> int operator()(T, double) { return 2; } };
int operator+(N, int) { return 1; } template<class T> int operator+(T, double) { return 2; } int operator-(N, long) { return 1; } template<class T> int operator-(T, int) { return 2; }
namespace q { struct Z {}; int a(Z, int) { return 1; } template<class T> int a(T, double) { return 2; } template<class T> int b(T, double) { return 2; } } int b(q::Z, int) { return 1; }
int main() { N n; M m; const N cn; char c[3] = "a"; printf("%d %d %d %d %d\n", p1(n, 'c'), p2(1, 'c'), p2(1, &n), 0, p2(1, 1.f)); printf("%d %d %d %d\n", p3(c), p3("a"), p4(1), p4(1L)); printf("%d %d %d %d\n", p5(1, 2), p5(1, 'c'), p9(1, 'c'), p9(1, 2)); printf("%d %d %d %d %d %d %d\n", p6(n), p6(cn), p6(m), p7(n), p7(m), p8(&n), p8(&m));
  S s(n, 'c'), s2(n, 1.f); printf("%d %d %d %d %d %d %d\n", s.m(n, 'c'), s.k, s2.k, s.c("x"), s.c(c), S::s(1), S::s(1L)); printf("%d %d %d %d\n", s(n, 'c'), n + 'c', n - 1, n + 2.f); q::Z z; printf("%d %d\n", a(z, 'c'), b(z, 'c')); }
