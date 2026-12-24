// a using-declaration of a name that its namespace has not, among those that have it
namespace N1 { int f(), *g; struct S; typedef int T, U; enum E { e1 }; template<class Q> Q t(Q); int h(int a) { return a; } enum class EC { a }; namespace N4 { int x4(); }
 template<class T> struct TC { }; template<class T> struct TF; template<class T> using TA = T; using TB = int; struct Z { int z; } zo; template<class T> constexpr T vt = 1; static_assert(true); int arr[2]; }
namespace N2 { extern "C" int c1(); extern "C" { int c2(); } using N1::f; inline namespace I { int i; } }
namespace N3 { int m3; }
namespace N3 { void m4(); }
using N1::f; using N1::g; using N1::S; using N1::T; using N1::U; using N1::E; using N1::e1; using N1::t; using N1::h; using N1::EC; using N1::N4::x4; using N1::TC; using N1::TF; using N1::TA; using N1::TB; using N1::zo; using N1::vt; using N1::arr;
using N2::c1; using N2::c2; using N2::i; using N3::m3; using N3::m4;
using N1::zz;
using N1::N4::x5;
namespace N3 { using N1::zz3; int w() { using N3::m3; using N1::f; using N3::zz4; return 0; } }
int u() { using N1::zz5; using N3::m4; return 0; }
struct D { int k; }; struct E1 : D { using D::k; };
