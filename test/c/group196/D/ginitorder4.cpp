#include <cstdio>
int f();
int v = (f(), 3);
struct K { int a; K(int x) : a(x) { std::printf("K%d\n", a); } ~K() { std::printf("~K%d\n", a); } };
K k((f(), 7));
K k2 = f() ? (f(), 9) : 8;
int main() { std::printf("%d %d %d\n", v, k.a, k2.a); return 0; }
int f() { std::printf("f\n"); return 1; }
