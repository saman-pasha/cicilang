// global objects of aggregate classes whose items the run time makes (1.6.172): a base, a nested member, an array member, a default
// member initializer, a const one, an array of them, a copy, a static one, a namespace's, one with a destructor, a slice of a
// class with a table and the library's array -- each made before main
#include <cstdio>
#include <array>
int f() { return 6; }
struct Pt { int x, y; int sum() const { return x + y; } };
struct Der : Pt { int z; };
struct Nest { Pt p; int a[2]; Der d; };
struct Dflt { int a = 4; int b; };
Pt g1 = {f(), 3};
Der g2 = {{f(), 6}, 7};
Nest g3 = {{1, f()}, {f(), 2}, {{3, 4}, f()}};
const Pt g4 = {f() + 1, 1};
Pt garr[2] = {{f(), 3}, {1, 2}};
Pt g5 = garr[0];
Dflt g7 = {f()};
static Pt g8{f(), f()};
namespace n { Pt g9 = {f(), 9}; }
struct Dt { int v; ~Dt() { std::printf("~Dt %d\n", v); } };
Dt gd = {f() + 1};
struct Hd { Dt d; int w; };
Hd gh = {{f() + 2}, 3};
struct V { virtual int g() const { return 1; } int v = 4; };
struct D : V { int g() const override { return 2; } };
D d1;
const V cv = d1;
V nv = d1;
std::array<int, 2> ga = {f(), 2};
const std::array<int, 3> gc = {1, f(), 3};
struct Holder { std::array<int, 2> a; int n; };
Holder gho = {{f(), 4}, 5};
int main() { std::printf("%d %d %d %d %d %d %d %d %d\n", g1.sum(), g2.x + g2.z, g3.p.y + g3.a[0] + g3.d.z, g4.x, garr[0].x, g5.y, g7.a + g7.b, g8.sum(), n::g9.sum()); std::printf("%d %d %d\n", gd.v, gh.d.v, gh.w); const V *pv = &cv; const V *qv = &nv; std::printf("%d %d %d\n", pv->g(), qv->g(), pv->v); std::printf("%d %d %d %d %d\n", ga[0], ga[1], gc[1], gho.a[0] + gho.a[1], gho.n); return 0; }
