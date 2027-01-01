#include <cstdio>
struct M { int v; M(int a = 1) : v(a) {} }; union U { int : 4; int u = 3; float f; }; struct S { M m; int : 3; int a = 5; int : 0; int b = 6; U w; };
int main() { S s = { .m = 2, .b = 7 }, t = { 8, 9 }, z{}; U u{}, v{ 4 }; const S arr[] = { { .a = 1 }, { 1, 2, 3 }, {} }; std::printf("%d %d %d %d %d %d %d %d %d\n", s.a, s.b, t.a, t.b, z.b, u.u, v.u, s.w.u, z.w.u); std::printf("%d %d %d %d %d\n", arr[0].a, arr[0].b, arr[1].b, arr[2].a, arr[2].m.v); return 0; }
