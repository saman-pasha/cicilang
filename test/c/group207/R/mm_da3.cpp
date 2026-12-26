#include <cstdio>
const int d[2] = {4, 5}; const char ch[] = {'a', 'b', 'c'}; const int m[2][3] = {{1, 2, 3}, {4, 5, 6}}; const unsigned char u8[2] = {200, 7}; const int part[4] = {9};
struct R { int a; int b[2]; struct In { int z; } in; }; const R r = {2, {3, 4}, {6}};
static const R rs[2] = {{1, {2, 3}, {4}}, {5, {6, 7}, {8}}};
enum { E = d[0], F = r.b[1], G = m[1][2], H = ch[1], I = u8[0] + 1, J = part[3], K = rs[1].in.z, L = d[E - 4] * 2 };
enum class Ec : int { p = 5, q };
struct B { int x : d[0]; unsigned y : r.a; unsigned z : 3; };
struct S { static const int t[2]; }; const int S::t[2] = {3, 4}; enum { T = S::t[1] };
enum { V = 8 };
int main() { B b; b.x = 7; b.y = 3; enum { Loc = d[1] + m[0][1] }; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", E, F, G, H, I, J, K, L, (int)Ec::q, b.x, b.y, (int)sizeof(B), T, V, Loc); }
