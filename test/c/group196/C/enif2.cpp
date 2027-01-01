extern "C" int printf(const char *, ...);
#define EI(c) __attribute__((enable_if(c, "")))
int g(int x) { return 1; }
int g(int x) EI(true) { return 2; }
int h(int x) { return 3; }
int h(int x) EI(x > 1) { return 4; }
int o(int x) EI(true) { return 5; }
template <class T> int t(T x) EI(sizeof(T) == 4) { return 6; }
template <class T> int t(T x) { return 7; }
struct S { int m(int x) EI(x > 1) { return 8; } int m(long x) { return 9; } };
int ap(int (*f)(int)) { return f(5); }
int main() { int (*p)(int) = g; int (*q)(int) = h; int (*r)(int) = &o; auto a = o; printf("%d %d %d %d %d\n", p(1), q(5), r(1), a(3), ap(g));
  printf("%d %d\n", t(1), t(2.0)); S s; int n = 5; printf("%d %d\n", s.m(3), g(n)); }
