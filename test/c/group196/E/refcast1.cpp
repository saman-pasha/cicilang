#include <utility>
#include <cstdio>
struct S { int a, b; }; struct A { int x = 1; }; struct B { int y = 2; }; struct D : A, B { int z = 3; }; struct T { int v; T(int k) : v(k) {} T(T &&o) : v(o.v) { o.v = 0; } };
int g = 5; const int cg = 6; S gs{1, 2}; D gd; T gt(9); int ga[2] = {7, 8};
int &&r1 = std::move(g); int &r2 = static_cast<int &>(g); int &r3 = const_cast<int &>(cg); S &&r4 = std::move(gs); int &&r5 = std::move(gs).b; B &r6 = static_cast<B &>(gd); T &&r7 = std::move(gt); const int &&r8 = std::move(cg); auto &&r9 = std::move(g); int &r10 = static_cast<int (&)[2]>(ga)[1]; const long r11 = 5; struct K { static inline int &&m = std::move(g); static B &q; }; B &K::q = gd; double &&r12 = static_cast<double &&>(2.5);

int main() { r1 = 50; r4.a = 11; r5 = 12; r6.y = 13; r7.v = 14; r9 += 1; r10 = 15; K::m += 1; K::q.y += 1; static int &&s = std::move(g); s += 1; r12 += 1;
 std::printf("%d %d %d %d %d %d %d %d %ld %d %g %d\n", g, r2, r3, gs.a, gs.b, gd.y, gt.v, r8, r11, ga[1], r12, gd.z); return 0; }
