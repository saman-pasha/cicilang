
struct S { int v; S(int x) : v(x) {} };
struct T { int v; constexpr T(int x) : v(x) {}
  ~T() {} };
struct U { int v; constexpr U(int x) : v(x) {} ~U(); };
struct V { S s; };
struct W { T t; int k; };
struct Z { Z(); int k; };
struct D : S { using S::S; }; struct D2 : S { D2(int k); }; struct Al { constexpr Al() {} ~Al() = default; int k = 1; }; class Pv { int a; public: constexpr int g() const { return 1; } };
template <class X> struct Tm { X x; Tm(X y) : x(y) {} }; struct Tc { int q; template <class X> constexpr Tc(X x) : q(x) {} };
constexpr Al a; constexpr Pv p{}; constexpr Tc tc(3); static_assert(a.k + p.g() + tc.q == 5);
