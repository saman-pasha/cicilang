// a function's default arguments over its declarations, one set: a prototype's beside the definition, over two, a block's own, a template's (1.6.196)
extern "C" int printf(const char *, ...);
int x = 5; int d1(int a, int b = x); int d1(int a = 4, int b); int d1(int a, int b) { return a * 10 + b; } int d1(char c, int b = 1) { return b; }
template <class T> T t1(T a, T b = 5); template <class T> T t1(T a, T b) { return a * 10 + b; }
namespace n { int e(int a, int b = 6); int e(int a, int b) { return a + b; } int e(int *p, int q = 3); int e(int *p, int q) { return q; } }
struct S { int m(int a, int b = 7); static int s(int a = 1, int b = 2); S(int a, int b = 3); int v; }; int S::m(int a, int b) { return a + b; } int S::s(int a, int b) { return a + b; } S::S(int a, int b) : v(a + b) { }
int bl(int a, int b); static int sl(int a, int b = 9); extern "C" int cc(int a, int b = 8); extern "C" int cc(int a, int b) { return a + b; }
int va(int a = 3, ...); int va(int a, ...) { return a; }
int dn(int, int = 5); int dn(int a, int b)
{ return a * 10 + b; }
template <class T, int N = 3> int h(T); template <class T, int N> int h(T a) { return N + a; } template <class T> T t2(T a, T b = T(7)); template <class A, class R = long> struct Q; template <class A, class R> struct Q { static int n() { return sizeof(R); } };
int main() { printf("%d %d %d %d %d\n", dn(1), h(1), t2(1), t2(2.0) > 26, Q<int>::n());
  int x = 1; printf("%d %d %d %d\n", d1(1), d1(), d1(1, 2), d1('a')); printf("%d %d\n", t1(1), t1(1, 2)); printf("%d %d\n", n::e(1), n::e(&x)); S s(1); printf("%d %d %d\n", s.m(1), S::s(), s.v);
  { int bl(int a, int b = 11); printf("%d\n", bl(1)); } { int bl(int a, int b = 12); printf("%d\n", bl(1)); } printf("%d %d %d\n", sl(1), cc(1), va()); return x - 1;
}
int bl(int a, int b) { return a + b; } static int sl(int a, int b) { return a + b; }
template <class U> U t2(U x, U y) { return x * 10 + y; }
