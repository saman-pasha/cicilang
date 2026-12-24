// ... and what stays: the same types by other words, a class's own types, a template's parameters by other names, explicit specializations (1.6.196)
#include <cstdio>
#include <cstddef>
typedef int my_int; enum Col { red = 4 };
struct S {
  typedef int value; using P = const char *;
  static int s; static unsigned u; static const long c; static int arr[]; static Col col;
  int m(value); value k(int, long int) const; int o(int); int o(char *); int p(const int, const char *const); my_int q(my_int); int r(int a[3]); int fp(int (*)(int)); std::size_t z(); const char *w(P);
  unsigned x(long unsigned); S &self(); int def(int a = 3); int va(int, ...);
};
int S::s = 1; unsigned int S::u = 2; const long int S::c = 3; int S::arr[] = {1, 2, 3}; Col S::col = red;
int S::m(int a) { return a; } int S::k(int a, long b) const { return a + (int)b; } int S::o(int d) { return d; } int S::o(char *c) { return *c; }
int S::p(int a, const char *b) { return a + *b; } int S::q(int a) { return a; } int S::r(int *a) { return a[1]; } int S::fp(int f(int)) { return f(2); }
size_t S::z() { return 9; } S::P S::w(const char *a) { return a + 1; } unsigned S::x(unsigned long a) { return (unsigned)a; } S &S::self() { return *this; } int S::def(int a) { return a; } int S::va(int a, ...) { return a; }
template <class T, int N> struct D { static int q; static T tt; T f(T); int g(int) const; struct I { int z(T); }; template <class U> int mt(U, int); typedef T vt; vt h(vt *); };
template <class A, int M> int D<A, M>::q = M; template <class A, int M> A D<A, M>::tt = 5;
template <class A, int M> A D<A, M>::f(A a) { return a; } template <class A, int M> int D<A, M>::g(int a) const { return a + M; }
template <class A, int M> int D<A, M>::I::z(A a) { return a + M; } template <class A, int M> template <class V> int D<A, M>::mt(V v, int k) { return (int)v + k; }
template <class A, int M> typename D<A, M>::vt D<A, M>::h(vt *p) { return *p; }
template <> int D<char, 1>::g(int a) const { return a * 100; }
template <> int D<long, 1>::g(int a) const { return a * 10; }
template <> int D<char, 2>::q = 77;
template <class... Ts> struct V { static int n(); }; template <class... Us> int V<Us...>::n() { return sizeof...(Us); }
typedef struct TD { int t(); static int s; int v; TD(); ~TD(); } TD_t; int TD_t::t() { return v; } int TD_t::s = 7; TD_t::TD() : v(6) { } TD_t::~TD() { printf("d\n"); }
struct N { struct I { int f(); static int z; }; }; typedef N::I NI; int NI::f() { return 9; } int NI::z = NI().f() + 1;
int two(int x) { return x * 2; }
struct RS { static int &r; static const int *const p; static int *q[2]; }; int rv = 4; int &RS::r = rv; const int *const RS::p = &rv; int *RS::q[2] = { &rv, 0 };
struct VA { int o(int a); int o(int a, ...); }; int VA::o(int a) { return a + 70; } int VA::o(int a, ...) { return a + 80; }   // two overloads by the ellipsis
int main() {
  S a; char c = 'c'; int ar[3] = {1, 2, 3}; D<int, 3> d; D<int, 3>::I i; int five = 5; D<char, 1> dc; TD_t t; NI n;
  printf("%d %u %ld %d %d %d %d %d %d %d\n", S::s, S::u, S::c, S::arr[2], S::col, a.m(1), a.k(1, 2), a.o(3), a.o(&c), a.p(1, "a"));
  printf("%d %d %d %zu %s %u %d %d %d\n", a.q(4), a.r(ar), a.fp(two), a.z(), a.w("xy"), a.x(6), a.self().def(), a.va(8, 1), d.q);
  printf("%d %d %d %d %d %d %d %d %d\n", d.tt, d.f(4), d.g(5), i.z(6), d.mt(1.5, 2), d.h(&five), dc.g(2), D<char, 2>::q, V<int, char>::n());
  printf("%d %d %d %d\n", t.t(), TD_t::s, n.f(), NI::z); VA va; printf("%d %d %d\n", va.o(1, 2), RS::r, *RS::q[0] + *RS::p); return 0;
}
