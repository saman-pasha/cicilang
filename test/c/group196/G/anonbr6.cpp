// ... whose members have default initializers, the inner list giving them nothing (1.6.196)
#include <cstdio>
struct D { int a; struct { int b = 5; int c = 6; int e; }; int d = 7; };
struct G { struct { int b = 5; int c = -6; struct { int e = 8, f; }; }; int d; };
int main() {
  D d = { 1, { 2 }, 8 }; std::printf("%d %d %d %d %d\n", d.a, d.b, d.c, d.e, d.d); D e = { 1, {}, 8 }; std::printf("%d %d %d %d %d\n", e.a, e.b, e.c, e.e, e.d);
  G g = { { 1 }, 2 }; std::printf("%d %d %d %d %d\n", g.b, g.c, g.e, g.f, g.d); G h = { { 1, 2, { 3 } }, 2 }; std::printf("%d %d %d %d %d\n", h.b, h.c, h.e, h.f, h.d);
}
