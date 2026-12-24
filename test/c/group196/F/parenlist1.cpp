#include <cstdio>
struct S { int v; S(int x) : v(x) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); } ~S() { printf("-%d ", v); } };
struct N { S a; S b = S(7); int k = 5; };
struct B { int x; int y = 4; }; struct C { int x, y; };
struct K { C c; B b; K() : c({1, 2}), b({3}) {} };
int main() { { N q({S{9}, 1}); printf("| "); } { B b({6}); C c({7, 8}); B *p = new B({9}); K k; printf("%d %d %d %d %d %d %d %d %d %d\n", b.x, b.y, c.x, c.y, p->x, p->y, k.c.x, k.c.y, k.b.x, k.b.y); delete p; } }
