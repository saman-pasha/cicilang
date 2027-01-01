// the names of such an auto said nothing more of at their uses, and a static member's list of two types
#include <initializer_list>
struct P { int a; };
int f1() { auto y{ P{ 1 }, P{ 2 } }; y.size(); int k = y; y = nullptr; return y.b; }
int f2() { auto z{ }; z->x(); return z[3]; }
struct S { static constexpr auto k = { 1, 2.5 }; static constexpr int n = 3; };
int f3() { int m = "a"; return m; }
