// 1.6.214: a using-directive's names beside those of the namespace that it stands in
extern "C" int printf(const char *, ...);
namespace n { int x = 20; int f() { return x + 1; } struct S { int v = 5; }; enum E { a = 30 }; typedef long T; int only = 2; namespace deep { int z = 70, x = 71; } }
namespace k { using namespace n; int t() { return x + f(); } int x = 9; int f() { return 3; } struct S { int v = 6; }; enum E { a = 40 }; typedef char T; int u() { S s; return x + n::x + f() + s.v + a + (int)sizeof(T) + only; } namespace in { int v() { return x + f() + only; } int only = 8; int w() { return only; } } }
namespace j { int x = 100; int u() { using namespace n; return x + f(); } int w() { using namespace n::deep; { int z = 1; return x + z; } } } namespace n { int q() { using namespace deep; return z + f(); } } namespace o { int x = 1; namespace p { using namespace n; int u() { return x + f(); } } namespace p { int f() { return 1000; } int w() { return x + f(); } } }
int main() { printf("%d %d %d %d %d %d %d %d %d\n", k::t(), k::u(), k::in::v(), k::in::w(), j::u(), j::w(), n::q(), o::p::u(), o::p::w()); return 0; }
