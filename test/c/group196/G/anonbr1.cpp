// the braces of an anonymous struct in its holder's list (1.6.196)
#include <cstdio>
struct S { int a; struct { int b, c; }; int d; };
struct T { int a; union { int b; char c; }; int d; int get() const { return a + b + d; } };
struct U { struct { int x, y; }; struct { struct { int z; }; int w; }; };
S g = { 1, { 3, 4 }, 5 };
int main() {
  S s = { 1, { 3, 4 }, 5 }; S t = { 1, 2, 3, 4 }; S u = { 1, { 7 } }; T v = { 1, { 2 }, 3 }; T w{ 1, { .c = 'a' }, 3 }; U x = { { 1, 2 }, { { 3 }, 4 } }; U y = { 1, 2, 3, 4 };
  std::printf("%d %d %d %d\n", g.a, g.b, g.c, g.d); std::printf("%d %d %d %d\n", s.a, s.b, s.c, s.d); std::printf("%d %d %d %d\n", t.a, t.b, t.c, t.d);
  std::printf("%d %d %d %d\n", u.a, u.b, u.c, u.d); std::printf("%d %d %d %d\n", v.a, v.b, v.d, v.get()); std::printf("%d %c %d\n", w.a, w.c, w.d); std::printf("%d %d %d %d | %d %d %d %d\n", x.x, x.y, x.z, x.w, y.x, y.y, y.z, y.w);
  int k = 9; S z = { k, { k + 1, k + 2 }, k + 3 }; std::printf("%d %d %d %d\n", z.a, z.b, z.c, z.d); S *p = new S{ 1, { 2, 3 }, 4 }; std::printf("%d %d\n", p->c, p->d); delete p;
  S arr[2] = { { 1, { 2, 3 }, 4 }, { 5, { 6, 7 }, 8 } }; std::printf("%d %d\n", arr[1].b, arr[0].d);
}
