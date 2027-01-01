#include <cstdio>
#include <type_traits>
#include <utility>
namespace n1 {
template <class T> struct Pr { T t; Pr(); int f(); int g() { return 1; } static int s; }; template <> struct Pr<void> { int k; Pr(); int f(); int g(); static int s; };
template <class T> Pr<T>::Pr() : t(5) { puts("primary"); } template <class T> int Pr<T>::f() { return 2; } template <class T> int Pr<T>::s = 7;
Pr<void>::Pr() : k(6) { puts("spec"); } int Pr<void>::f() { return 3; } int Pr<void>::g() { return 4; } int Pr<void>::s = 8;
int go() { Pr<void> p; Pr<int> q; printf("%d %d %d %d %d %d\n", p.f(), q.f(), p.g(), q.g(), Pr<void>::s, Pr<int>::s); return p.k; }
}
namespace n2 {
template <class T> struct Q { T t; Q(); int f(); int g(); static int s; template <class U> int h(U); struct N { int k(); }; ~Q(); };
template <class T> struct Q<T *> { int f(); int g(); static int s; Q(); template <class U> int h(U); struct N { int k(); }; ~Q(); };
template <> struct Q<char> { int f(); int g(); static int s; Q(); template <class U> int h(U); struct N { int k(); }; ~Q(); };
template <class T> Q<T>::Q() : t(1) { puts("p"); } template <class T> Q<T *>::Q() { puts("part"); } Q<char>::Q() { puts("full"); }
template <class T> Q<T>::~Q() { puts("~p"); } template <class T> Q<T *>::~Q() { puts("~part"); } Q<char>::~Q() { puts("~full"); }
template <class T> int Q<T>::f() { return 1; } template <class T> int Q<T *>::f() { return 2; } int Q<char>::f() { return 3; }
template <class T> int Q<T>::g() { return 4; } template <class T> int Q<T *>::g() { return 5; } int Q<char>::g() { return 6; }
template <class T> int Q<T>::s = 7; template <class T> int Q<T *>::s = 8; int Q<char>::s = 9;
template <class T> template <class U> int Q<T>::h(U) { return 10; } template <class T> template <class U> int Q<T *>::h(U) { return 11; } template <class U> int Q<char>::h(U) { return 12; }
template <class T> int Q<T>::N::k() { return 13; } template <class T> int Q<T *>::N::k() { return 14; } int Q<char>::N::k() { return 15; }
template <> int Q<long>::f() { return 16; } template <> int Q<long *>::g() { return 17; }
int go() { Q<int> a; Q<int *> b; Q<char> c; Q<long> d; Q<long *> e; printf("%d%d%d ", a.f(), b.f(), c.f()); printf("%d%d%d ", a.g(), b.g(), c.g()); printf("%d%d%d ", Q<int>::s, Q<int *>::s, Q<char>::s);
  printf("%d %d %d ", a.h(1), b.h(1), c.h(1)); Q<int>::N n; Q<int *>::N m; Q<char>::N o; printf("%d %d %d ", n.k(), m.k(), o.k()); printf("%d %d %d %d\n", d.f(), d.g(), e.f(), e.g()); return 0; }
}
namespace n3 {
template <class T> struct Q { template <class U> int h(U); }; template <> struct Q<char> { template <class U> int h(U); };
template <class T> template <class U> int Q<T>::h(U) { return 10; } template <class U> int Q<char>::h(U) { return 12; }
int go() { Q<int> a; Q<char> c; return a.h(1) + 10 * c.h(1); }
}
namespace n4 {
template <class T> struct Q { int k; }; template <> struct Q<char> { template <class U> int h(U); };
template <class U> int Q<char>::h(U) { return 12; }
int go() { Q<char> c; return c.h(1); }
}
namespace n5 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int v; template <class U> Q(U u); };
template <class U> Q<char>::Q(U u) : v(u + 1) { }
int go() { Q<char> c(4); return c.v; }
}
namespace n6 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int v; template <class U, int N = 2> int h(U) const; };
template <class U, int N> int Q<char>::h(U) const { return sizeof(U) * N + v; }
int go() { Q<char> c{ 3 }; return c.h(1) + c.h<char, 7>('c'); }
}
namespace n7 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int v; template <class U> operator U() const; };
template <class U> Q<char>::operator U() const { return v * 2; }
int go() { Q<char> c{ 3 }; long l = c; return l; }
}
namespace n8 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int v; template <class U> static int s(U u); struct N { template <class U> int k(U); }; };
template <class U> int Q<char>::s(U u) { return u * 3; } template <class U> int Q<char>::N::k(U) { return sizeof(U); }
int go() { Q<char>::N n; return Q<char>::s(5) + n.k(2.5); }
}
namespace n9 {
template <class T> struct Q { int v = 2; template <class U> operator U() const; template <class U> Q(U u); };
template <class T> template <class U> Q<T>::operator U() const { return v * 2; } template <class T> template <class U> Q<T>::Q(U u) : v(u + 1) { }
int go() { Q<char> c(3); long l = c; return l; }
}
namespace n10 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); static int z; }; template <> struct Q<char> { int w; int f(); template <class U> int g(U); template <class U> operator U() const; };
template <class T> int Q<T *>::f() { return v; } int Q<char>::f() { return w; } template <class U> int Q<char>::g(U u) { return u + w; } template <class T> int Q<T *>::z = sizeof(v); template <class U> Q<char>::operator U() const { return w * 2; }
int go() { Q<int *> p{ 3 }; Q<char> c{ 4 }; long l = c; return p.f() * 10 + c.f() + c.g(1) + Q<int *>::z * 100 + l; }
}
namespace n11 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; static int z; }; template <class T> int Q<T *>::z = sizeof(v);
int go() { return Q<int *>::z; }
}
namespace n12 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); };
template <class T> int Q<T *>::f() { return v; }
int go() { Q<int *> p{ 3 }; return p.f(); }
}
namespace n13 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int v; int f(); };
int Q<char>::f() { return v; }
int go() { Q<char> p{ 3 }; return p.f(); }
}
namespace n14 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); static int z; };
template <class T> int Q<T *>::z = sizeof(v);
int go() { return Q<int *>::z; }
}
namespace n15 {
template <class T> struct Q { int v; int f(); static int z; };
template <class T> int Q<T>::z = sizeof(v);
int go() { return Q<int *>::z; }
}
namespace n16 {
struct Q { int v; int f(); static int z; };
int Q::z = sizeof(v);
int go() { return Q::z; }
}
namespace n17 {
template <class T> struct Q { int v; static int z; Q(); };
template <class T> int Q<T>::z = sizeof(v); template <class T> Q<T>::Q() { }
int go() { return Q<int *>::z; }
}
namespace n18 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); static int z; }; template <> struct Q<char> { int w; int f(); };
template <class T> int Q<T *>::f() { return v; } int Q<char>::f() { return w; } template <class T> int Q<T *>::z = sizeof(v);
int go() { Q<int *> p{ 3 }; Q<char> c{ 4 }; return p.f() * 10 + c.f() + Q<int *>::z * 100; }
}
namespace n19 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int w; template <class U> int g(U); template <class U> operator U() const; };
template <class U> int Q<char>::g(U u) { return u + w; } template <class U> Q<char>::operator U() const { return w * 2; }
int go() { Q<char> c{ 4 }; long l = c; return c.g(1) + l; }
}
namespace n20 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int w; template <class U> operator U() const; }; template <class T> struct Q<T *> { int v; int f(); };
template <class T> int Q<T *>::f() { return v; } template <class U> Q<char>::operator U() const { return w * 2; }
int go() { Q<char> c{ 4 }; long l = c; Q<int *> p{ 3 }; return l + p.f(); }
}
namespace n21 {
template <class T> struct Q { int a; }; template <> struct Q<char> { int w; int f(); }; template <class T> struct Q<T *> { int v; int f(); };
template <class T> int Q<T *>::f() { return v; } int Q<char>::f() { return w; }
int go() { Q<char> c{ 4 }; Q<int *> p{ 3 }; return c.f() + p.f(); }
}
namespace n22 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); static int z; };
template <class T> int Q<T *>::f() { return v; } template <class T> int Q<T *>::z = sizeof(v);
int go() { Q<int *> p{ 3 }; return p.f() * 10 + Q<int *>::z * 100; }
}
namespace n23 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; int f(); static int z; };
template <class T> int Q<T *>::f() { return v; }
template <class T> int Q<T *>::z = sizeof(v);
int go() { Q<int *> p{ 3 }; return p.f() * 10 + Q<int *>::z * 100; }
}
namespace n24 {
template <class T> struct Q { int v; int f(); static int z; };
template <class T> int Q<T>::f() { return v; }
template <class T> int Q<T>::z = sizeof(v);
int go() { Q<int *> p{ 3 }; return p.f() * 10 + Q<int *>::z * 100; }
}
namespace n25 {
template <class T> struct Q { int v; static int z; };
template <class T> int Q<T>::z = sizeof(v);
int go() { Q<int *> p{ 3 }; return p.v * 10 + Q<int *>::z * 100; }
}
namespace n26 {
template <class T> struct Q { int a; }; template <class T> struct Q<T *> { int v; static int z; }; template <> struct Q<char> { int w; int f(); };
int Q<char>::f() { return w; } template <class T> int Q<T *>::z = sizeof(v);
int go() { Q<char> c{ 4 }; return c.f() + Q<int *>::z * 10; }
}
namespace n27 {
struct R { int w; int f(); }; template <class T> struct Q { int v; static int z; };
int R::f() { return w; } template <class T> int Q<T>::z = sizeof(v);
int go() { R c{ 4 }; return c.f() + Q<int *>::z * 10; }
}
namespace n28 {
struct R { int w; int f() { return w; } }; template <class T> struct Q { int v; static int z; };
template <class T> int Q<T>::z = sizeof(v);
int go() { R c{ 4 }; return c.f() + Q<int *>::z * 10; }
}
namespace n29 {
int f() { return 4; } template <class T> struct Q { int v; static int z; };
template <class T> int Q<T>::z = sizeof(v);
int go() { return f() + Q<int *>::z * 10; }
}
namespace n30 {
struct A { int v; static int z; static int y; int f(); }; struct B { int w; char c; };
int A::z = sizeof(v); int A::y = sizeof(A::v) + sizeof(v + 1L);
int go() { return A::z * 10 + A::y; }
}
namespace n31 {
template <class T> struct A { int v; static int z; static int y; int f(); }; struct B { int w; char c; };
template <class T> int A<T>::z = sizeof(v); template <class T> int A<T>::y = sizeof(A::v) + sizeof(v + 1L);
int go() { return A<int>::z * 10 + A<int>::y; }
}
namespace n32 {
template <class T> struct A { T v; static int z; static int y; int f(); }; struct B { int w; char v; };
template <class T> int A<T>::z = sizeof(v); template <class T> int A<T>::y = sizeof(A::v) + sizeof(v + 1L);
int go() { return A<int>::z * 10 + A<int>::y; }
}
namespace n33 {
struct A { int v; static int z; static int y; int f(); }; struct B { char v; };
int A::z = sizeof(v); int A::y = sizeof(A::v) + sizeof(v + 1L);
int go() { return A::z * 10 + A::y; }
}
namespace n34 {
template <class T> struct A { T v; static int z; int f(); }; struct B { int w; char v; };
template <class T> int A<T>::z = sizeof(v);
int go() { return A<int>::z; }
}
namespace n35 {
template <class T> struct A { T v; static int z; int f(); }; struct B { int w; char v; };
template <class T> int A<T>::z = sizeof(A::v);
int go() { return A<int>::z; }
}
namespace n36 {
template <class T> struct A { T v; static int z; int f(); }; struct B { int w; char v; };
template <class T> int A<T>::z = sizeof(v + 1L);
int go() { return A<int>::z; }
}
namespace n37 {
template <class T> struct A { T v; static const int z = sizeof(A::v); static const int y = sizeof(A<T>::v); int f() { return sizeof(A::v); } };
int go() { return A<int>::z + A<char>::y + A<short>().f(); }
}
namespace n38 {
template <class T> struct A { T v; static int z; int f(); };
template <class T> int A<T>::z = sizeof(A<T>::v);
int go() { return A<int>::z; }
}
namespace n39 {
struct S { int k; S(const char *) : k(3) { } S(int k) : k(k) { } ~S() { printf("~%d ", k); } int f() const { return k + 100; } int f() { return k; } }; struct D : S { D() : S(1) { } };
template <class T> void p() { puts(__PRETTY_FUNCTION__); }
template <class A, class B> using C = decltype(false ? std::declval<A>() : std::declval<B>());
int go() { p<C<const S &, const char *const &>>(); p<C<const char *const &, const S &>>(); p<C<const char *, const S>>(); p<C<const char *, S &>>(); p<C<S, const char *>>(); p<C<int, const S &&>>();
  p<C<const S &, D>>(); p<C<D, const S &>>(); p<C<S &, D &>>(); p<C<const S &, D &>>(); p<C<D &, const S &>>(); p<C<const S, S>>(); p<C<S &&, const S &&>>(); p<C<S &&, const S &>>();
  const S cs(7); S s(8); for (int i = 0; i < 2; i++) { printf("%d ", (i ? "x" : cs).f()); printf("%d ", (i ? cs : 9).f()); printf("%d ", (i ? 4 : s).f()); S t = i ? 5 : cs; printf("%d\n", t.f()); } return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
  printf(" = %d\n", n15::go());
  printf(" = %d\n", n16::go());
  printf(" = %d\n", n17::go());
  printf(" = %d\n", n18::go());
  printf(" = %d\n", n19::go());
  printf(" = %d\n", n20::go());
  printf(" = %d\n", n21::go());
  printf(" = %d\n", n22::go());
  printf(" = %d\n", n23::go());
  printf(" = %d\n", n24::go());
  printf(" = %d\n", n25::go());
  printf(" = %d\n", n26::go());
  printf(" = %d\n", n27::go());
  printf(" = %d\n", n28::go());
  printf(" = %d\n", n29::go());
  printf(" = %d\n", n30::go());
  printf(" = %d\n", n31::go());
  printf(" = %d\n", n32::go());
  printf(" = %d\n", n33::go());
  printf(" = %d\n", n34::go());
  printf(" = %d\n", n35::go());
  printf(" = %d\n", n36::go());
  printf(" = %d\n", n37::go());
  printf(" = %d\n", n38::go());
  printf(" = %d\n", n39::go());
}
