#include <concepts>
extern "C" int printf(const char *, ...);
template<class T1> concept Ct1 = requires(T1 c1){ { c1+c1 } -> std::integral; };
namespace n1 { template <class T1> concept J1 = sizeof(T1) == 4; }
template<class T1> concept Cn1 = requires(T1 c1){ { c1+c1 } -> n1::J1; };
static_assert(Ct1<double>);
static_assert(Cn1<double>);
template <Ct1 T1> void f1(T1); template <Cn1 T1> void g1(T1);
int go1() { f1(1.5);
  g1(2.5); }
template <int N2> struct A2 { };
template <class T2, int N2> concept C2 = requires { typename T2::template X2<N2 - 1>; };
template <class T2> concept D2 = requires { typename A2<sizeof(T2) - 1>::q2; };
template <class T2> requires C2<T2, 4> int f2(T2) { return 1; }
template <class T2> requires D2<T2> int g2(T2) { return 1; }
int go2() { f2(1); g2(2); }
template <class T3, int N3> concept C3 = requires { typename T3::template X3<N3 - 1>; };
template <class T3> requires C3<T3, 4> int f3(T3) { return 1; }
struct S3 { }; struct R3 { template <int N3> struct X3 { }; }; struct Q3 { struct X3 { }; };
int go3() { f3(1);
  f3(S3());
  f3(R3());
  f3(Q3());
}
int main() { return 0; }
