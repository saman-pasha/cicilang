#include <cstdio>
namespace n1 {
struct A { struct N { int f() { return 1; } int g() const noexcept { return 3; } }; }; struct B { struct N { int f() noexcept { return 2; } int g() const { return 4; } }; };
int go() { A::N a; B::N b; printf("%d %d %d %d %d\n", a.f(), b.f(), a.g(), b.g(), noexcept(a.f()) + 2 * noexcept(b.f())); return 0; }
}
namespace n2 {
struct A { struct N { int f(); }; }; struct B { struct N { int f() noexcept; }; };
int A::N::f() { return 1; } int B::N::f() noexcept { return 2; }
int go() { A::N a; B::N b; printf("%d %d\n", a.f(), b.f()); return 0; }
}
namespace n3 {
struct A { struct N { int f(int k = 1) { return k; } }; }; struct B { struct N { int f(int k = 2) noexcept { return k; } }; };
namespace n { struct N { int f(int k = 5) { return k; } }; } struct N { int f(int k = 6) noexcept { return k; } };
int go() { A::N a; B::N b; n::N c; N d; printf("%d %d %d %d\n", a.f(), b.f(), c.f(), d.f()); return 0; }
}
namespace n4 {
int v = 1; int f() { return 10; }
struct K { static int v; static int s; static int t; static int f() { return 20; } static int u; static const int arr[3]; static int a[]; enum { E = 7 }; typedef short TY; static int z; struct N { static int q; static int v2; }; static int v2; }; enum { E = 9 }; int v2 = 100; typedef long TY;
int K::v = 5; int K::s = v + 1; int K::t = f(); int K::u = E; const int K::arr[3] = {v, E, sizeof(TY)}; int K::a[E] = {E}; int K::z = sizeof(a) / sizeof(a[0]); int K::v2 = 200; int K::N::v2 = 300; int K::N::q = v2 + v;
int go() { printf("%d %d %d %d %d %d %d %d %d\n", K::v, K::s, K::t, K::u, K::arr[0], K::arr[1], K::arr[2], K::z, K::N::q); return 0; }
}
namespace n5 {
namespace n { int v = 1; namespace m { int v = 2; struct K { static int v; static int s; static int *p; static int &r; static const char *t; }; int K::v = 30; int K::s = v; int *K::p = &v; int &K::r = v; const char *K::t = v ? "a" : "b"; } }
template <class T> struct G { static T v; static T s; }; int v = 4; template <class T> T G<T>::v = 40; template <class T> T G<T>::s = v;
struct L { static L inst; static int c; int k; L(int a = c) : k(a) { } static int mk() { return c + 1; } }; int L::c = 6; L L::inst(c);
int go() { using namespace n::m; printf("%d %d %d %s %d %d %d\n", K::s, *K::p, K::r, K::t, G<int>::s, L::inst.k, L().k); return 0; }
}
namespace n6 {
namespace n { int v = 1; namespace m { int v = 2; struct K { static int v; static int s; static int *p; static int &r; static const char *t; }; int K::v = 30; int K::s = v; int *K::p = &v; int &K::r = v; const char *K::t = v ? "a" : "b"; } }
int go() { using namespace n::m; printf("%d %d %d %s\n", K::s, *K::p, K::r, K::t); return 0; }
}
namespace n7 {
template <class T> struct G { static T v; static T s; }; int v = 4; template <class T> T G<T>::v = 40; template <class T> T G<T>::s = v;
int go() { printf("%d\n", G<int>::s); return 0; }
}
namespace n8 {
struct L { static L inst; static int c; int k; L(int a = c) : k(a) { } static int mk() { return c + 1; } }; int L::c = 6; L L::inst(c);
int go() { printf("%d %d\n", L::inst.k, L().k); return 0; }
}
namespace n9 {
struct K { static int a[]; static int z; static const char n[]; static int w; }; int K::a[3] = {1, 2}; int K::z = sizeof(a) / sizeof(a[0]); const char K::n[] = "abc"; int K::w = sizeof n + sizeof(K::a);
int go() { printf("%d %d %d\n", K::z, K::w, (int)sizeof(K::n)); return 0; }
}
namespace n10 {
struct L { static L inst; static int c; int k; L(int a = c) : k(a) { } static int mk() { return c + 1; } enum { E = 8 }; static L e; static int z; struct T { }; static T t(T); static L g(L, int); struct M { int q; }; static M m; }; int L::c = 6; L L::inst(c); L L::e(E); int L::z(c); L::T L::t(T) { return {}; } L L::g(L, int) { return 3; }
int go() { printf("%d %d %d %d %d\n", L::inst.k, L().k, L::e.k, L::z, L::g(1, 2).k); L::t({}); return 0; }
}
namespace n11 {
namespace n { struct L { static L inst; static int c; int k, j; L(int a, int b) : k(a), j(b) { } static const int w = 4; static L two; }; int L::c = 6; L L::inst(c, w); }
n::L n::L::two(w, c); template <class T> struct G { static int c; static T t; }; template <class T> int G<T>::c = 3; template <class T> T G<T>::t(c);
int go() { printf("%d %d %d %d %d\n", n::L::inst.k, n::L::inst.j, n::L::two.k, n::L::two.j, G<int>::t); return 0; }
}
namespace n12 {
namespace n { struct L { static int c; int k, j; L(int a, int b) : k(a), j(b) { } static const int w = 4; static L two; }; int L::c = 6; }
n::L n::L::two(w, c);
int go() { printf("%d %d\n", n::L::two.k, n::L::two.j); return 0; }
}
namespace n13 {
template <class T> struct G { static int c; static T t; }; template <class T> int G<T>::c = 3; template <class T> T G<T>::t(c);
int go() { printf("%d\n", G<int>::t); return 0; }
}
namespace n14 {
struct G { static int c; static int t; static int u; }; int G::c = 3; int G::t{c}; int G::u = {c};
int go() { printf("%d %d\n", G::t, G::u); return 0; }
}
namespace n15 {
namespace n { struct G { static int c; static int t; }; } int n::G::c = 3; int n::G::t(c); int n::G::*pp = nullptr; struct H { struct N { static int c; static int t; static int d(int); }; }; int H::N::c = 9; int H::N::t(c); int H::N::d(int c) { return c; }
int go() { printf("%d %d %d\n", n::G::t, H::N::t, H::N::d(2)); return 0; }
}
namespace n16 {
struct K { static int a[]; static const char n[]; }; int K::a[3] = {1, 2}; const char K::n[] = "abc"; int w = sizeof(K::n); static_assert(sizeof(K::a) == 12);
int go() { int s = 0; for (int x : K::a) s += x; printf("%d %d %d\n", w, (int)sizeof(K::n), s); return 0; }
}
namespace n17 {
extern int a[]; int a[3] = {1, 2}; int w = sizeof(a) / sizeof(a[0]); namespace n { extern const char t[]; const char t[] = "abcd"; int q = sizeof(t); } struct S { static int b[]; static int c; }; int S::b[] = { 1, 2, 3, 4 }; int S::c = sizeof b / sizeof *b;
int go() { printf("%d %d %d\n", w, n::q, S::c); return 0; }
}
namespace n18 {
extern int a[]; int a[3] = {1, 2}; int w = sizeof(a) / sizeof(a[0]);
int go() { printf("%d %d\n", w, (int)sizeof(a)); return 0; }
}
namespace n19 {
namespace n { extern const char t[]; const char t[] = "abcd"; int q = sizeof(t); int f() { return sizeof(t); } }
int go() { printf("%d %d %d\n", n::q, (int)sizeof(n::t), n::f()); return 0; }
}
namespace n20 {
namespace n { extern int t[]; } int n::t[2]; int q = sizeof(n::t); extern int u[4]; extern int u[]; int z = sizeof(u); int u[4];
int go() { printf("%d %d %d\n", q, (int)sizeof(n::t), z); return 0; }
}
namespace n21 {
struct S { static int b[]; static int c; }; int S::b[] = { 1, 2, 3, 4 }; int S::c = sizeof b / sizeof *b;
int go() { printf("%d\n", S::c); return 0; }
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
}
