#include <cstdio>
#include <new>
namespace n1 {
namespace n8 { namespace a { struct Q { int a; }; int Q(int x) { return x * 2; } } using a::Q; }
namespace n10 { namespace a { struct Q { int a; }; int Q; } int go() { using a::Q; Q = 4; struct Q q = { 1 }; return Q - 4 + q.a - 1; } }
int go() { return n10::go(); }
}
namespace n2 {
namespace n8 { namespace n { enum m { t = 11 }; } int go() { n::m k = n::t; return k - 11; } }
namespace n11 { namespace m { } }
int go() { return n8::go(); }
}
namespace n3 {
namespace n10 { namespace n { typedef int n; } int go() { n::n k = 11; return k - 11; } }
namespace n11 { namespace n { enum class c { p, q }; enum e { r }; }
using n::c::q;
using n::e;
int go() { return (int)q - 1; } }
int go() { return n10::go() + n11::go(); }
}
namespace n4 {
namespace n8 { namespace n { enum m { t = 11 }; } int go() { n::m k = n::t; return k - 11; } }
namespace n10 { namespace n { typedef int n; } int go() { n::n k = 11; return k - 11; } }
namespace n11 {
namespace n { enum class c { p, q }; enum e { r }; }
namespace m { using n::c::p; }
int go() { return (int)m::p; } }
int go() { return n8::go() + n10::go() + n11::go(); }
}
namespace n5 {
namespace n8 { namespace n { enum m { t = 11 }; } int go() { n::m k = n::t; return k - 11; } }
namespace n11 { namespace n { enum class c { p, q }; } namespace m { using n::c::p; } int go() { return (int)m::p; } }
int go() { return n8::go() + n11::go(); }
}
namespace n6 {
namespace n8 { namespace n { enum m { t = 11 }; } int go() { n::m k = n::t; return k - 11; } }
namespace n11 { int p; namespace m { using n11::p; } int go() { return (int)m::p; } }
int go() { return n8::go() + n11::go(); }
}
namespace n7 {
namespace n8 { namespace n { struct m { int t; }; } int go() { n::m k = {11}; return k.t - 11; } }
namespace n11 { namespace m { int p; } int go() { return (int)m::p; } }
int go() { return n8::go() + n11::go(); }
}
namespace n8 {
namespace n12 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } struct M { int k; int f() { int (*a)(int) = n::k; return a(1); } int g() { int (*a)(int) = &n::k; return a(1); } int (*h)(int) = n::k; int (*i)(int) = &n::k; }; int go() { M m{5}; return m.f() + m.g() + m.h(1) + m.i(1) - 8; }
}
namespace n26 { template <class T> struct k { static const int value = 0; }; }
int go() { return n12::go(); }
}
namespace n9 {
namespace n12 { namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } struct M { int k; int (*i)(int) = &n::k; }; int go() { M m{5}; return m.i(1) - 2; } }
namespace n26 { template <class T> struct k { static const int value = 0; }; }
int go() { return n12::go(); }
}
namespace n10 {
namespace n12 { namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } struct M { int k; int f() { int (*a)(int) = n::k; return a(1); } int g() { int (*a)(int) = &n::k; return a(1); } }; int go() { M m{5}; return m.f() + m.g() - 4; } }
namespace n26 { template <class T> struct k { static const int value = 0; }; }
int go() { return n12::go(); }
}
namespace n11 {
namespace n26 { constexpr int k = 6; }
namespace n31 { namespace n { int k(int x) { return x; } int k(long x) { return x * 10; } }
struct M { int (*f)(long); int (*k)(int); }; M gn = {&n::k, &n::k}; int go() { return gn.f(1) - 10 + gn.k(1) - 1; } }
int go() { return n31::go(); }
}
namespace n12 {
namespace n26 { constexpr int k = 6; }
namespace n31 { namespace n { int k(int x) { return x; } int k(long x) { return x * 10; } }
struct M { int (*f)(long) = 0; int (*k)(int) = &n::k; }; M gm; int go() { M m; return gm.k(1) - 1 + m.k(1) - 1; } }
int go() { return n31::go(); }
}
namespace n13 {
namespace n26 { constexpr int k = 6; }
namespace n31 { namespace n { int k(int x) { return x; } int k(long x) { return x * 10; } }
struct M { int (*f)(long) = 0; int (*k)(int) = &n::k; }; int go() { M o{&n::k}; M s = M{0, n::k}; return o.f(1) - 10 + s.k(1) - 1; } }
int go() { return n31::go(); }
}
namespace n14 {
namespace n26 { constexpr int k = 6; }
namespace n31 { namespace n { int k(int x) { return x; } int k(long x) { return x * 10; } }
struct M { int (*f)(long) = 0; int (*k)(int) = 0; }; int go() { M s{0, n::k}; M t{0, &n::k}; M u = {0, n::k}; return s.k(1) + t.k(1) + u.k(1) - 3; } }
int go() { return n31::go(); }
}
namespace n15 {
namespace n26 { constexpr int k = 6; }
namespace n31 { namespace n { int k(int x) { return x; } }
struct M { int (*f)(long) = 0; int (*k)(int) = 0; }; int go() { M s = M{0, n::k}; return s.k(1) - 1; } }
int go() { return n31::go(); }
}
namespace n16 {
namespace n4 { int f(int k) { return k; } }
namespace n15 { namespace n { struct n { static int s; static int f() { return 1; } }; int n::s = 3; int f() { return 9; } } int go() { return n::n::f() - 1; } }
int go() { return n15::go(); }
}
namespace n17 {
namespace n15 { namespace n { struct n { static int s; static int f() { return 1; } }; int n::s = 3; int f() { return 9; } } int go() { return n::n::f() - 1; } }
int go() { return n15::go(); }
}
namespace n18 {
namespace n4 { int f(int k) { return k; } }
namespace n15 { namespace n { struct n { static int s; static int f() { return 1; } }; int f() { return 9; } } int n::n::s = 3; int go() { return n::n::f() - 1; } }
int go() { return n15::go(); }
}
namespace n19 {
namespace n4 { int f(int k) { return k; } }
namespace n15 { struct n { static int s; static int f() { return 1; } }; int n::s = 3; int f() { return 9; } int go() { return n::f() - 1; } }
int go() { return n15::go(); }
}
namespace n20 {
namespace n5 { int f(const int (&x)[2]) { return 1; } int f(const int (&x)[3]) { return 2; } }
namespace n8 { constexpr long g(long a) { return a; } template <long N> struct R { static constexpr long num = N; }; template <class P> R<g(P::num)> f() { return {}; } int go() { return (int)decltype(f<R<4>>())::num - 4; } }
int go() { return n8::go(); }
}
namespace n21 {
namespace n5 { int g(int x) { return 1; } }
namespace n8 { constexpr long g(long a) { return a; } template <long N> struct R { static constexpr long num = N; }; template <class P> R<(P::num)> h() { return {}; } int go() { return (int)decltype(h<R<4>>())::num - 4; } }
int go() { return n8::go(); }
}
namespace n22 {
namespace n5 { int g(int x) { return 1; } int f(int x) { return 1; } struct R { }; namespace a { struct R { static const int num = 1; }; R mk(); } }
namespace n8 { constexpr long g(long a) { return a; } template <long N> struct R { static constexpr long num = N; template <class T> struct rb { static const int v = sizeof(T); }; }; template <class P> R<g(P::num)> f() { return {}; } struct S { short s; }; namespace a { struct R { static const int num = 7; }; R mk(); R mk(int); }
int go() { return (int)decltype(f<R<4>>())::num - 4 + decltype(a::mk())::num - 7 + decltype(f<R<5>>())::template rb<S>::v - 2 + decltype(a::mk(1))::num - 7; } }
int go() { return n8::go(); }
}
namespace n23 {
namespace n20 { struct B { int q; }; template <class T> struct V { T t; }; }
namespace n22 { struct A { int a; virtual ~A() {} }; struct B : A { int b; }; template <class T> struct V { T t; ~V() { } }; typedef B C; int go() { alignas(B) char buf[sizeof(B)]; B *q = new (buf) B(); q->~B(); q = new (buf) B(); q->B::~B(); q = new (buf) B(); q->~C(); alignas(V<int>) char b2[sizeof(V<int>)]; V<int> *v = new (b2) V<int>(); v->~V(); v = new (b2) V<int>(); v->~V<int>(); return 0; } }
int go() { return n22::go(); }
}
int main() {
  printf("1: "); printf("= %d\n", n1::go());
  printf("2: "); printf("= %d\n", n2::go());
  printf("3: "); printf("= %d\n", n3::go());
  printf("4: "); printf("= %d\n", n4::go());
  printf("5: "); printf("= %d\n", n5::go());
  printf("6: "); printf("= %d\n", n6::go());
  printf("7: "); printf("= %d\n", n7::go());
  printf("8: "); printf("= %d\n", n8::go());
  printf("9: "); printf("= %d\n", n9::go());
  printf("10: "); printf("= %d\n", n10::go());
  printf("11: "); printf("= %d\n", n11::go());
  printf("12: "); printf("= %d\n", n12::go());
  printf("13: "); printf("= %d\n", n13::go());
  printf("14: "); printf("= %d\n", n14::go());
  printf("15: "); printf("= %d\n", n15::go());
  printf("16: "); printf("= %d\n", n16::go());
  printf("17: "); printf("= %d\n", n17::go());
  printf("18: "); printf("= %d\n", n18::go());
  printf("19: "); printf("= %d\n", n19::go());
  printf("20: "); printf("= %d\n", n20::go());
  printf("21: "); printf("= %d\n", n21::go());
  printf("22: "); printf("= %d\n", n22::go());
  printf("23: "); printf("= %d\n", n23::go());
  return 0;
}
