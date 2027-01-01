#include <cstdio>
struct S { int v; S(int x) : v(x) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); } ~S() { printf("-%d ", v); } };
struct N { S a; S b = S(7); int k = 5; };
struct B { int x; int y = 4; };
struct D { int v; ~D() { printf("-%d ", v); } };
N g({S{9}, 1}), g2{N{S{3}}}; B gb({6}), gc = B{B{7}}; int z = 1;
N mk(int k) { return N{N{S{k}}}; }
template <class T> T dup(const T &t) { return T{t}; }
int main() { printf("%d %d %d %d %d %d\n", gb.x, gb.y, gc.x, gc.y, g.b.v, g2.b.v); { N a = mk(4); N b{mk(5)}; N c = N{mk(6)}; N d = N{a}; N e = dup(b); printf("%d | ", d.k); } printf("\n"); { D q{4}; D r = dup(q); D s = D{D{D{5}}}; r.v = 6; printf("| "); } printf("\n"); }
