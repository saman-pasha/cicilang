extern "C" int printf(const char *, ...);
namespace a { namespace p { enum class K : unsigned char { a, b, none }; } namespace q { enum class K : unsigned char { c, none }; enum U { u0 = 7, none }; } }
enum class Q { none = 40, c };
using GQ = a::q::K; typedef a::q::U TU;
namespace w { using J = a::p::K; using L = Q; }
struct C { using P = a::p::K; using Q = a::q::K; typedef a::q::U V; static int f(P x) { return x == P::none ? 1 : x == P::b ? 2 : 0; } static int g(Q x) { switch (x) { case Q::none: return 5; case Q::c: return 6; } return 0; } int h() { return V::none + (int)::Q::none; } };
struct D : C { int k() { return (int)Q::none + (int)P::none; } };
template <class T> struct X { using E = typename T::Q; static constexpr int v = (int)E::none; static int m(typename T::P p) { return p == T::P::none; } };
template <C::Q v> struct Y { static constexpr int n = (int)v; };
int main() { using M = a::p::K; typedef a::q::K N; 
  printf("%d %d %d %d\n", (int)M::none, (int)N::none, (int)GQ::none, (int)TU::none);
  printf("%d %d %d %d\n", (int)w::J::none, (int)w::L::none, (int)C::P::none, (int)C::Q::none);
  printf("%d %d %d %d %d\n", C::f(C::P::none), C::g(C::Q::none), C::g(C::Q::c), C().h(), D().k());
  printf("%d %d %d\n", X<C>::v, X<C>::m(a::p::K::none), Y<C::Q::none>::n);
  { using M = a::q::K; printf("%d\n", (int)M::none); } printf("%d %d\n", (int)M::none, (int)Q::none);
  static_assert((int)M::none == 2); int arr[(int)N::none + 1]; printf("%d\n", (int)sizeof arr); constexpr M z = M::none; printf("%d\n", (int)z);
  auto lam = [](M m) { return m == M::none ? (int)N::none : -1; }; printf("%d\n", lam(M::none)); return 0; }
