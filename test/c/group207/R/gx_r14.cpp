#include <cstdio>
namespace n1 {
namespace a { namespace n { int f() { return 9; } struct T { int k; }; int s = 5; enum E { e1 = 4 }; } int go() { n::T t{2}; return n::f() + n::s + t.k + n::e1 - 20; } }
namespace b { struct n { int v; static int s; n(int a); n() : v(0) {} ~n(); int g() const; static int f() { return 1; } enum E { e1 = 7 }; struct In { int q; int h(); }; typedef long L; template <class U> U u(U x); operator int() const; }; int n::s = 3; n::n(int a) : v(a) {} n::~n() {} int n::g() const { return v + s; } int n::In::h() { return q + 1; } template <class U> U n::u(U x) { return x + v; } n::operator int() const { return v * 2; }
int go() { n x(4); n::In i{6}; n::L l = 2; n::E e = n::e1; return x.g() - 7 + n::f() - 1 + i.h() - 7 + (int)l - 2 + e - 7 + x.u(1) - 5 + (int)x - 8; } }
int go() { return a::go() + b::go(); }
}
namespace n2 {
namespace a { namespace n { int f() { return 9; } } }
namespace b { enum class n { p = 1, q }; int go() { n x = n::q; switch (x) { case n::p: return 1; case n::q: return 0; } return 2; } }
namespace c { enum n { p = 1, q }; int go() { n x = n::q; return x - c::n::q; } }
namespace d { template <class T> struct n { T t; static int f() { return sizeof(T); } static T s; }; template <class T> T n<T>::s = 5; int go() { n<char> x{'a'}; return x.t - 'a' + n<char>::f() - 1 + n<short>::s - 5; } }
namespace e { struct Q { static int f() { return 3; } int k; typedef int V; }; typedef Q n; int go() { n x{2}; n::V v = 2; return n::f() - 3 + x.k - v; } }
namespace f { struct Q { static int f() { return 3; } }; using n = Q; int go() { return n::f() - 3; } }
int go() { return b::go() + c::go() + d::go() + e::go() + f::go(); }
}
namespace n3 {
namespace a { namespace n { int f() { return 9; } } }
struct n { static int f() { return 2; } static int s; int g(); }; int n::s = 4; int n::g() { return 6; }
namespace b { int go() { n x; return n::f() - 2 + n::s - 4 + x.g() - 6 + a::n::f() - 9; } }
int go() { return b::go() + n::f() - 2; }
}
namespace n4 {
namespace a { namespace n { int f() { return 9; } } struct X { struct n { static int f() { return 4; } int k; }; n m; int go() { return n::f() - 4 + m.k; } }; int go() { X x{{0}}; return x.go() + n::f() - 9 + X::n::f() - 4; } }
namespace b { int go() { struct n { int k; enum { r = 3 }; }; n x{2}; return x.k - 2 + n::r - 3; } }
int go() { return a::go() + b::go(); }
}
namespace n5 {
namespace b { struct n { static int f() { return 1; } static int s; }; int n::s = 3; }
namespace a { namespace n { int f() { return 9; } int s = 8; } int go() { return n::f() - 9 + n::s - 8 + b::n::f() - 1 + b::n::s - 3; } }
namespace c { using b::n; int go() { return n::f() - 1 + n::s - 3; } } namespace d { using namespace b; int go() { return n::f() - 1; } } namespace e { namespace n = a::n; int go() { return n::f() - 9; } }
int go() { return a::go() + c::go() + d::go() + e::go(); }
}
namespace n6 {
namespace a { namespace n { int f() { return 9; } } struct X { struct n { static int f() { return 4; } int k; }; n m; int go() { return n::f() - 4 + m.k; } }; int go() { X x{{0}}; return x.go() + n::f() - 9 + X::n::f() - 4; } }
int go() { return a::go(); }
}
namespace n7 {
namespace a { namespace n { int f() { return 9; } } int go() { return n::f() - 9; } }
namespace b { int go() { struct n { int k; enum { r = 3 }; }; n x{2}; return x.k - 2 + n::r - 3; } }
int go() { return a::go() + b::go(); }
}
namespace n8 {
namespace n { int f() { return 9; } }
int g1() { struct n { int k; enum { r = 3 }; }; n x{2}; return x.k - 2 + n::r - 3; } int g2() { return n::f() - 9; }
int go() { return g1() + g2(); }
}
namespace n9 {
namespace n { int f() { return 9; } }
int g1() { struct n { int k; }; n x{2}; return x.k - 2; } int g2() { return n::f() - 9; }
int go() { return g1() + g2(); }
}
namespace n10 {
namespace n { int f() { return 9; } }
struct X { struct n { static int f() { return 4; } }; int go() { return n::f() - 4; } }; int g2() { return n::f() - 9; }
int go() { X x; return x.go() + g2(); }
}
namespace n11 {
namespace e { struct Q { int k; }; typedef Q n; }
namespace n3 { struct n { static int s; int g(); }; int n::s = 4; int n::g() { return 6; } int go() { n x; return x.g() - 6 + n::s - 4; } }
int go() { return n3::go(); }
}
namespace n12 {
namespace e { struct Q { int k; }; typedef Q n; }
namespace n3 { struct n { static int s; }; int n::s = 4; int go() { return n::s - 4; } }
int go() { return n3::go(); }
}
namespace n13 {
namespace e { struct Q { int k; }; typedef Q n; }
namespace n3 { struct n { int g(); }; int n::g() { return 6; } int go() { n x; return x.g() - 6; } }
int go() { return n3::go(); }
}
namespace n14 {
namespace e { struct Q { int k; }; using n = Q; }
namespace n3 { struct n { int g(); n(); }; n::n() { } int n::g() { return 6; } int go() { n x; return x.g() - 6; } }
int go() { return n3::go(); }
}
namespace n15 {
namespace n3 { struct n { static int s; int g(); }; int n::s = 4; int n::g() { return 6; } int go() { n x; return x.g() - 6 + n::s - 4; } }
namespace e { struct Q { int k; }; typedef Q n; int go() { n x{3}; return x.k - 3; } }
int go() { return n3::go() + e::go(); }
}
namespace n16 {
namespace a { namespace n { int f() { return 9; } } }
namespace e { struct Q { int k; }; typedef Q n; }
struct n { static int s; int g(); }; int n::s = 4; int n::g() { return 6; } int g1() { n x; return x.g() - 6 + n::s - 4; }
int go() { return g1(); }
}
namespace n17 {
namespace e { struct Q { int k; static int f() { return 3; } int g(); static int s; }; typedef Q n; int n::g() { return 8; } int n::s = 2; }
namespace a { namespace n { int f(); } int n::f() { return 5; } int go() { return n::f() - 5; } }
namespace b { struct Q { int g(); }; typedef Q R; int R::g() { return 1; } typedef Q n; } namespace c { struct n { int g(); template <class T> T h(T x); struct In { int i(); }; }; int n::g() { return 2; } template <class T> T n::h(T x) { return x; } int n::In::i() { return 4; } }
struct Z { int g(); static int s; }; typedef Z Y; int Y::g() { return 6; } int Y::s = 7; namespace d { typedef int Z; int go() { Y y; return y.g() - 6 + Y::s - 7; } }
int go() { e::Q q{1}; b::Q p; c::n m; c::n::In i; return q.g() - 8 + e::n::s - 2 + e::n::f() - 3 + a::go() + p.g() - 1 + m.g() - 2 + m.h(3) - 3 + i.i() - 4 + d::go(); }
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
  return 0;
}
