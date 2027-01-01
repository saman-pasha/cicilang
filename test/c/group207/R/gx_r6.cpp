#include <stddef.h>
#include <cstdio>
#include <vector>
#include <new>
namespace n1 {
typedef unsigned long mysz; int mine(mysz n); int mine(unsigned long n) { return (int)n; } int go() { return mine(4) - 4; }
}
namespace n2 {
typedef size_t mysz; extern "C" int mine(mysz n); int mine(unsigned long n) { return (int)n; } int go() { return mine(4) - 4; }
}
namespace n3 {
int mine(size_t n); int mine(unsigned long n) { return (int)n; } int go() { return mine(4) - 4; }
}
namespace n4 {
typedef struct S *P; struct S { int a; }; int f(P p); int f(S *p) { return p->a; } typedef int A3[3]; int g(A3 a); int g(int *a) { return a[1]; } typedef int Fn(int); int h(Fn f); int h(int (*f)(int)) { return f(2); } int k(int x) { return x; } int go() { S s{0}; int a[3] = {}; return f(&s) + g(a) + h(k) - 2; }
}
namespace n5 {
typedef unsigned long mysz; typedef int I; int f(mysz n); int f(unsigned long n = 4); int f(unsigned long n) { return (int)n; } int g(mysz n = 5); int g(unsigned long n) { return (int)n + 1; } static int h(I a, mysz b = 2); static int h(int a, unsigned long b) { return a * 10 + (int)b; } int h(const char *s) { return 7; } template <class T> int k(T a, mysz b); template <class T> int k(T a, unsigned long b) { return (int)a + (int)b; } struct C { int m(mysz a) const; int m(int a) const { return 1; } static int s(I a); }; int C::m(unsigned long a) const { return 2; } int C::s(int a) { return a; } namespace n { int q(mysz); int q(char *); } int n::q(unsigned long a) { return 3; } int n::q(char *) { return 4; }
int go() { C c; printf("%d %d %d %d %d %d %d %d %d %d\n", f(), g(), h(1), h(1, 1), h("a"), k(1, 2), c.m(1ul), c.m(1), C::s(6), n::q(1)); printf("%d\n", n::q((char *)0));  return 0; }
}
namespace n6 {
typedef const int CI; typedef int *IP; typedef const char *S; struct T { int a; }; typedef T U; typedef U &UR; using V = volatile int; typedef int (*FP)(int); typedef unsigned char u8; enum E { e1 }; typedef E E2;
static int a(CI *p); static int a(const int *p) { return 1; } static int a(int *p) { return 2; } static int b(IP p); static int b(int *p) { return 3; } static int b(const int *p) { return 4; } static int c(S s, int n = 3); static int c(const char *s, int n) { return n; } static int c(int) { return 0; }
static int d(UR u); static int d(T &t) { return 5; } static int d(const T &t) { return 6; } static int e(V *p); static int e(volatile int *p) { return 7; } static int e(int *p) { return 8; } static int f(FP g); static int f(int (*g)(int)) { return g(1); } static int f(int) { return 9; } static int g(const IP p); static int g(int *const p) { return 10; } static int g(long) { return 11; } static int h(u8 c); static int h(unsigned char c) { return 12; } static int h(char) { return 13; } static int i(E2 x); static int i(E x) { return 14; } static int i(int) { return 15; }
int sq(int x) { return x + 20; } struct C { static int m(CI *p); static int m(int *p); int n(UR u) const; int n(const T &u) const; }; int C::m(const int *p) { return 1; } int C::m(int *p) { return 2; } int C::n(T &) const { return 3; } int C::n(const T &) const { return 4; }
int go() { int x = 1; const int cx = 2; volatile int vx = 3; T t{1}; const T ct{2}; C o; printf("%d %d %d %d %d %d\n", a(&x), a(&cx), b(&x), b(&cx), c("a"), c(1)); printf("%d %d %d %d %d %d %d %d\n", d(t), d(ct), e(&vx), e(&x), f(sq), f(1), g(&x), g(1L)); printf("%d %d %d %d\n", h((u8)1), h('a'), i(e1), i(1)); printf("%d %d %d %d\n", C::m(&x), C::m(&cx), o.n(t), o.n(ct));  return 0; }
}
namespace n7 {
namespace a { struct Q { int a; }; int Q(int x) { return x * 2; } } int go() { using a::Q; struct Q q = { 1 }; return Q(3) - 6 + q.a - 1; }
}
namespace n8 {
namespace a { struct Q { int a; }; int Q(int x) { return x * 2; } } using a::Q; int go() { struct Q q = { 1 }; return Q(3) - 6 + q.a - 1; }
}
namespace n9 {
namespace a { struct Q { int a; }; int Q(int x) { return x * 2; } int Q() { return 12; } } int go() { using a::Q; struct Q q = { 1 }; return Q() - 12 + Q(3) - 6 + q.a - 1; }
}
namespace n10 {
namespace a { struct Q { int a; }; int Q; } int go() { using a::Q; Q = 4; struct Q q = { 1 }; return Q - 4 + q.a - 1; }
}
namespace n11 {
namespace a { enum Q { e1 }; int Q(int x) { return x * 2; } } int go() { using a::Q; enum Q q = a::e1; return Q(3) - 6 + q; }
}
namespace n12 {
namespace n { struct n { static int f() { return 1; } }; int f() { return 9; } } int go() { return n::f() - 9; }
}
namespace n13 {
namespace n { struct n { static int f() { return 1; } }; int f() { return 9; } } int go() { return n::n::f() - 1; }
}
namespace n14 {
namespace n { namespace deep { struct deep { static int g() { return 7; } }; int g() { return 8; } } } int go() { return n::deep::deep::g() * 10 + n::deep::g() - 78; }
}
namespace n15 {
namespace n { struct n { static int s; static int f() { return 1; } }; int n::s = 3; int f() { return 9; } } int go() { return n::n::f() - 1; }
}
namespace n16 {
namespace n { struct n { int k; static int f() { return 1; } }; int f() { return 9; } } int go() { n::n x = { 5 }; return n::n::f() - 1; }
}
namespace n17 {
namespace n { struct n { static int f() { return 1; } }; int f() { return 9; } } int go() { return n::n::f() + n::f() - 10; }
}
namespace n18 {
namespace n { struct n { static int f() { return 1; } struct in { int j; }; }; int f() { return 9; } } int go() { return n::n::f() - 1; }
}
namespace n19 {
namespace m { struct c { static int f() { return 1; } struct in { int j; }; }; int f() { return 9; } } int go() { return m::c::f() - 1; }
}
namespace n20 {
struct A { struct In { int q; struct Deep { int z; }; friend int dp(const Deep &d) { return d.z + 50; } }; enum Co { red = 3 }; enum class Sc { a = 6 }; friend int in(const In &i) { return i.q; } friend int en(Co c) { return c; } friend int sc(Sc s) { return (int)s; } friend int nn(const In::Deep &) { return 1; } };
namespace n { struct B { struct In { int q; }; friend int in(const In &i) { return i.q + 100; } template <class T> struct Tm { T t; }; template <class T> friend int tmf(const Tm<T> &t) { return t.t + 200; } }; } template <class T> struct W { T t; struct It { int k; }; friend int it(const It &i) { return i.k + 7; } };
int nn(...) { return 2; } struct D : A::In {}; int vf(const std::vector<A::In> &v) { return v[0].q; } template <class T> int call(const T &t) { return in(t); }
int go() { printf("%d %d %d %d\n", in(A::In{4}), en(A::red), sc(A::Sc::a), in(n::B::In{5})); printf("%d %d %d\n", tmf(n::B::Tm<int>{1}), it(W<int>::It{2}), call(A::In{9})); printf("%d %d\n", nn(A::In::Deep{1}), dp(A::In::Deep{1}));  return 0; }
}
namespace n21 {
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; int go() { B *r = new B[2](); delete[] r;  return 0; }
}
namespace n22 {
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; int go() { alignas(B) char buf[sizeof(B)]; B *q = new (buf) B(); q->~B();  return 0; }
}
namespace n23 {
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; struct H { B m; B n[2]; H() : m(), n() {} }; int go() { H h;  return 0; }
}
namespace n24 {
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; int go() { B c{}; B *p = new B(); delete p;  return 0; }
}
namespace n25 {
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; void take(const B &b) {} int go() { take(B()); const B &d = B(); B b = B();  return 0; }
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
  printf("24: "); printf("= %d\n", n24::go());
  printf("25: "); printf("= %d\n", n25::go());
  return 0;
}
