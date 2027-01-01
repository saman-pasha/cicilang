#include <cstdio>
namespace n1 {
namespace n { enum n { t = 11 }; } int go() { n::n k = n::t; return k - 11; }
}
namespace n2 {
namespace n { enum n { t = 11 }; } int ov(n::n) { return 1; } int go() { enum class E { t = 5 }; return ov(n::t) - 1; }
}
namespace n3 {
namespace n { enum n { t = 11 }; } int ov(n::n) { return 1; } int ov(int) { return 2; } int go() { return ov(n::t) + n::t + 1 - 13; }
}
namespace n4 {
namespace n { enum n { t = 11 }; int f(n x) { return x; } } int go() { return n::f(n::t) - 11; }
}
namespace n5 {
namespace n { enum n { t = 11 }; } int go() { n::n k; k = n::t; return k - 11; }
}
namespace n6 {
namespace n { struct n { int a; }; } int go() { n::n k = {3}; return k.a - 3; }
}
namespace n7 {
namespace n { enum n { t = 11 }; } n::n g = n::t; int go() { return g - 11; }
}
namespace n8 {
namespace n { enum m { t = 11 }; } int go() { n::m k = n::t; return k - 11; }
}
namespace n9 {
namespace n { enum n { t = 11 }; } int go() { const n::n k = n::t; return k - 11; }
}
namespace n10 {
namespace n { typedef int n; } int go() { n::n k = 11; return k - 11; }
}
namespace n11 {
namespace n { enum class c { p, q }; enum e { r }; }
using n::c::q;
using n::e;
struct S { enum E { a, b }; static int f(); };
namespace m { using n::c::p; }
int go() { return (int)q - 1; }
}
namespace n12 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (*p1)(int *) = f; int (*p2)(int *) = g; std::printf("%d %d\n", p1(&i), p2(&i)); return 0; }
}
namespace n13 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (*p3)(char, long) = h; int (*p4)(int, int) = k; std::printf("%d %d\n", p3('a', 2), p4(1, 2)); return 0; }
}
namespace n14 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (*p5)(const int *) = m; int (*p6)(int *) = m; std::printf("%d %d\n", p5(&c), p6(&i)); return 0; }
}
namespace n15 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (*p7)(char, int) = n; long (*p8)(int) = r; std::printf("%d %ld\n", p7('a', 1), p8(3)); return 0; }
}
namespace n16 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; std::printf("%d %d\n", call(f, &i), call(g, &i)); return 0; }
}
namespace n17 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; using a::z; using b::z; int (*p9)(int *) = z; std::printf("%d\n", p9(&i)); return 0; }
}
namespace n18 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (*q1)(int *) = S::s; std::printf("%d\n", q1(&i)); return 0; }
}
namespace n19 {
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T *) { return 1; }
template <class T> int g(T) { return 2; }
template <class T> int h(T, int) { return 1; }
template <class T> int h(T, long) { return 2; }
template <class T, class U> int k(T, U) { return 1; }
template <class T> int k(T, T) { return 2; }
template <class T> int m(const T *) { return 1; }
template <class T> int m(T *) { return 2; }
template <class... T> int n(T...) { return 1; }
template <class T> int n(T, int) { return 2; }
template <class T> long r(T) { return 2; } template <class T> int r(T) { return 3; }
namespace a { template <class T> int z(T) { return 1; } }
namespace b { template <class T> int z(T *) { return 2; } }
int call(int (*p)(int *), int *q) { return p(q); }
struct S { template <class T> static int s(T) { return 1; } template <class T> static int s(T *) { return 2; }
  template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } };
int go() { int i = 0; const int c = 0; int (S::*q2)(int *) = &S::t; S s; std::printf("%d\n", (s.*q2)(&i)); return 0; }
}
namespace n20 {
template <class T> int f(T) { return 1; }
int f(int *) { return 3; }
template <class T> int f(T *) { return 2; }
template <class T> int g(T);
template <class T> int g(T *);
template <class T> int g(T) { return 1; }
template <class T> int g(T *) { return 2; }
int go() { int i = 0; int (*p1)(int *) = f; int (*p2)(long *) = f; int (*p3)(int *) = g; int (*p4)(int) = &g; int (&r)(int *) = g;
  std::printf("%d %d %d %d %d\n", p1(&i), p2(nullptr), p3(&i), p4(1), r(&i)); return 0; }
}
namespace n21 {
template <class T> concept Small = sizeof(T) < 4;
template <class T> int f(T) { return 1; }
template <Small T> int f(T) { return 2; }
template <class T> struct B { T v; };
template <class T> int g(B<T>) { return 1; }
template <class T> int g(T) { return 2; }
template <template <class> class C, class T> int g(C<T>) { return 3; }
template <class T, int N> int h(T (&)[N]) { return 1; }
template <int N> int h(int (&)[N]) { return 2; }
template <class T> int h(T &) { return 3; }
int go() { int a[3]; int (*p1)(int) = f; int (*p2)(char) = f; int (*p3)(B<int>) = g; int (*p4)(int (&)[3]) = h; int (*p5)(long (&)[3]) = h; int (*p6)(long &) = h; long b[3]; long l = 0;
  std::printf("%d %d %d %d %d %d\n", p1(1), p2('a'), p3(B<int>{1}), p4(a), p5(b), p6(l)); return 0; }
}
namespace n22 {
namespace n { struct A { int v; }; void print(const A &a) { std::printf("n%d ", a.v); } }
struct B { int k = 3; void print(int x) { std::printf("B%d ", x + k); } };
template <class T> struct H { typedef T type; };
struct E : H<B>::type { void go() { print(4); } };
int go() { E e; e.go(); return 0; }
}
namespace n23 {
namespace n { struct A { int v; }; void print(const A &a) { std::printf("n%d ", a.v); } void show(int) { std::printf("ns "); } }
namespace m { void print(long) { std::printf("m "); } void show(int) { std::printf("ms "); } }
struct B { int k = 3; void print(int x) { std::printf("B%d ", x + k); } };
typedef B TB; using UB = TB; template <class T> struct H { typedef T type; }; template <class T> struct G : T { void p2() { this->print(1); } };
struct E : TB { void go() { print(4); } };
struct F : UB { void go() { print(5); } };
struct I : G<B> { void go() { print(6); } };
struct J : H<B>::type { void go() { print(7); n::show(1); } };
namespace n { struct K : TB { void go() { print(8); show(1); } }; typedef K KK; struct L : KK { void go2() { print(9); show(2); } }; }
namespace m { struct M : n::KK { void go2() { print(9); show(2); } }; void f(n::A a) { print(a); print(1); } }
int go() { E e; e.go(); F f; f.go(); I i; i.go(); J j; j.go(); n::K k; k.go(); n::L l; l.go2(); m::M q; q.go2(); m::f(n::A{2}); std::printf("\n"); return 0; }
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
