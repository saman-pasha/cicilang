#include <cstdio>
typedef int N; typedef long I;
namespace n { typedef int I; struct Q { int a(I) { return 1; } int a(long) { return 2; } }; }
struct O { typedef long N; struct In { int a(N) { return 1; } int a(int) { return 2; } }; };
struct B { typedef long N; };
struct D : B { int a(N) { return 3; } int a(int) { return 4; } };
struct S { int a(I) { return 5; } int a(int) { return 6; } int a(I *) { return 7; } int a(I &, int) { return 8; } };
template <class N> struct T { int a(N) { return 9; } int a(int, int) { return 10; } };
template <class N> struct T3 { int a(N *) { return 9; } int a(int *, int) { return 10; } int N2; };
struct V { int V; };
struct W { enum class E { W, X }; enum E2 { Y }; };
template <class T> struct U { typedef U self; U *next; U() : next(0) { } U(const U &) = default; ~U() { } T v; };
template <> struct U<int> { typedef U self; int v; };
template <class T> struct U<T *> { U() { } T *v; };
template <class T> T f(T a) { T b = a; { T c = b; return c; } }
template <class U> U g(U a) { int T = 3; return a + T; }
int T2 = 4;
template <class T2> int h(T2 a) { return (int) a; }
template <class X> struct Y { template <class Z> int m(Z z) { X x = X(); return (int) (x + z); } template <class Z> int k(Z z) { return 1; } };
template <template <class> class TT> struct Z { TT<char> t; };
struct H { typedef struct M { int a; } M; M m; struct K; K *k; struct K { int b; }; };
struct J { struct L *p; typedef int L2; void a(L2); void a(unsigned); };
struct C1 { int size; int Size() { return size; } C1() : size(3) { } };
template <class T, class U1> struct P { T T1; U1 U2; int f(T a, U1 b); };
template <class T, class U1> int P<T, U1>::f(T a, U1 b) { return (int) (a + b); }
struct F1 { friend int fr(F1, int N) { return N; } operator N() const { return 11; } };
union UU { int UU1; long l; };
int main() {
  n::Q q; O::In i; D d; S s; T<char> t; V v = { 5 }; U<char> u; U<int> ui; U<int *> up;
  printf("%d %d %d %d %d %d %d %d\n", q.a(1), q.a(1L), i.a(1L), i.a(1), d.a(1L), d.a(1), s.a(1L), s.a(1));
  printf("%d %d %d\n", t.a('c'), t.a(1, 2), v.V);
  printf("%d %d %d %d\n", f(3), g(4), h(5), Y<int>().m(6));
  P<int, long> p; printf("%d %d %d %d\n", p.f(1, 2L), C1().Size(), fr(F1(), 12), (int) F1());
}
