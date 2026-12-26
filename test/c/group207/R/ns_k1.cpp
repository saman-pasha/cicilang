extern "C" int printf(const char *, ...);
namespace c0 {
namespace c0 { struct S { int v; S(int a) : v(a) {} }; }
namespace c3 { struct S { int v; S(int a) : v(a) {} }; struct D : S { int k; D(int a) : S(a), k(a) {} }; }
int run() { c3::D d(4); return d.v; }
}
namespace c1 {
template <class A, class B> struct same { static const int v = 0; }; template <class A> struct same<A, A> { static const int v = 1; };
namespace c0 { int pk(int); } namespace c3 { struct P { int v; }; P pk(); int f() { return same<decltype(pk().v), int>::v; } } int run() { return c3::f(); }
}
namespace c2 {
namespace c3 { template <class A, class B> struct same { static const int v = 0; }; template <class A> struct same<A, A> { static const int v = 1; }; struct P { int v; }; P pk(); int f() { return same<decltype(pk().v), int>::v + same<decltype(pk()), P>::v; } } 
namespace c4 { template <class A, class B> struct same { static const int v = 0; }; template <class A> struct same<A, A> { static const int v = 1; }; struct P { char v; }; P pk(int); int f() { return same<decltype(pk(1).v), char>::v; } } int run() { return c3::f() + c4::f(); }
}
namespace c3 {
namespace c0 { struct S { int v; S(int a) : v(a) {} }; int k; template <class T> struct Q { T q; Q(T a) : q(a) {} }; struct B { }; }
namespace c3 { struct S { int v; S(int a) : v(a) {} }; int k = 9; typedef S B; template <class T> struct Q { T q; Q(T a) : q(a + 1) {} }; struct D : S { int k; D(int a); }; D::D(int a) : S(a), k(a + 1) {} struct E : B { E() : B(3) {} }; struct F : virtual S { F() : S(5) {} }; struct G : Q<int> { G() : Q<int>(6) {} }; struct H : Q<int> { H() : Q(7) {} }; template <class T> struct I : S { I() : S(8) {} }; struct J : c3::S { J() : c3::S(9) {} }; struct L : D { L() : D(2) {} L(int) : L() {} }; }
int run() { c3::D d(4); c3::L l(1); return d.v + d.k + c3::E().v + c3::F().v + c3::G().q + c3::H().q + c3::I<int>().v + c3::J().v + l.v; }
}
namespace c4 {
namespace c0 { struct P { int v; }; int pk(P); int n = 3; const int z = 4; template <int N> struct W { static const int v = N; }; }
namespace c3 { struct P { char v; }; P pk(P); const int z = 5; template <int N> struct W { static const int v = N + 1; }; template <class T, int N = 2> struct X { static const int v = sizeof(T) * N; typedef T t; static int f() { return v; } }; int f() { X<P, z>::t t; return X<P>::v + X<P, z>::v * 10 + X<decltype(pk(P()))>::f() + W<X<P, z>::v>::v + W<z>::v + sizeof(t); } }
int run() { return c3::f(); }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
  printf(" = %d\n", c1::run());
  printf(" = %d\n", c2::run());
  printf(" = %d\n", c3::run());
  printf(" = %d\n", c4::run());
}
