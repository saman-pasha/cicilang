// A USING-DIRECTIVE BRINGS THE NAMESPACES THAT ITS NAMESPACE HOLDS ([namespace.udir]/2): `using namespace n2; in::f()' over an n1::in and an n2::in was n1's.
extern "C" int printf(const char*,...);
namespace n1 { namespace in { enum M { Fast = 60 }; int f() { return 6; } template <class T> int t(T) { return 61; } struct S { int a = 62; static int s() { return 63; } }; int v = 64; } }
namespace n2 { namespace in { enum M { Fast = 30 }; int f() { return 3; } template <class T> int t(T) { return 31; } struct S { int a = 32; static int s() { return 33; } }; int v = 34; namespace de { int g() { return 35; } } } }
namespace n3 { namespace in { int f() { return 9; } } int h() { using namespace n2; return in::f(); } }
int k() { using namespace n1; return in::f() + in::v; }
int m() { using namespace n2; { in::S s; in::v += 1; return (int)in::M::Fast + in::f() + in::t(1) + s.a + in::S::s() + in::v + in::de::g(); } }
int o() { using namespace n2; using in::f; using namespace in::de; return f() + g(); }
using namespace n2;
int q() { return in::f() * 10 + n1::in::f(); }
namespace n1 { int r() { return in::f(); } namespace x { int r() { return in::f() + n2::in::f(); } } }
namespace n4 { int r() { return in::f(); } struct C { int m() { return in::v; } }; }
int main(){ printf("%d %d %d %d %d %d %d %d %d\n", n3::h(), k(), m(), o(), q(), n1::r(), n1::x::r(), n4::r(), n4::C().m()); return 0; }
