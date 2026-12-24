#include <cstdio>
struct Q { int a, b; };
struct P { union { Q q; int s; }; int w; Q z; };
struct B0 { int k; };
struct A1 : B0 { Q q; int j; };
struct N { struct { int u, v; }; union { int m; float g; }; int t = 9; };
N mk() { return {.v = 4, .m = 5}; }
int main() {
  P p1 = {{{1, 2}}, 3, {.a = 1, .b = 2}};
  P p2 = {.q = {.a = 1, .b = 2}, .w = 3};
  P p3 = {.s = 7, .z = {.b = 5}};
  A1 a1 = {{1}, {.a = 1}, 3};
  N n1 = {.u = 1, .g = 2.0f};
  std::printf("%d %d %d %d %d\n", p1.q.a, p1.q.b, p1.w, p1.z.a, p1.z.b);
  std::printf("%d %d %d %d\n", p2.q.a, p2.q.b, p2.w, p2.z.a);
  std::printf("%d %d %d\n", p3.s, p3.w, p3.z.b);
  std::printf("%d %d %d %d\n", a1.k, a1.q.a, a1.q.b, a1.j);
  std::printf("%d %d %g %d\n", n1.u, n1.v, n1.g, n1.t);
  std::printf("%d %d %d %d\n", mk().u, mk().v, mk().m, mk().t);
}
