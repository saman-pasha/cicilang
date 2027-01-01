#include <cstdio>
namespace n1 {
namespace c { namespace b { enum { v = 21 }; int w = 22; enum class b { v = 23 }; enum f { z = 24 }; } }
enum class b { v = 31 }; namespace d { enum class b { v = 41 }; int go() { return (int)b::v; } namespace e { int go() { return (int)b::v + (int)::n1::b::v + c::b::v + (int)c::b::b::v + c::b::f::z; } } }
int go() { printf("%d %d %d %d %d %d %d %d\n", c::b::v, c::b::w, (int)::n1::b::v, (int)b::v, (int)d::b::v, d::go(), d::e::go(), ::n1::c::b::v); return 0; }
}
namespace n2 {
enum m { k = 1, j = 2 }; namespace q { namespace m { enum { k = 3 }; const int j = 4; } int go() { return m::k * 10 + m::j + ::n2::m::k * 100; } } namespace m2 { enum m { k = 7 }; }
int go() { printf("%d %d %d %d %d %d\n", q::m::k, q::m::j, ::n2::m::k, m::j, q::go(), m2::m::k); return 0; }
}
namespace n3 {
enum m { k = 1, j = 2 }; namespace q { namespace m2 { enum { k = 3 }; const int j = 4; } }
int go() { printf("%d %d %d %d\n", q::m2::k, q::m2::j, ::n3::k, m::j); return 0; }
}
namespace n4 {
enum m { k = 1, j = 2 }; namespace q { namespace m { enum { k = 3 }; const int j = 4; } }
int go() { printf("%d %d %d %d\n", q::m::k, q::m::j, ::n4::k, j); return 0; }
}
namespace n5 {
enum m { k = 1, j = 2 }; namespace q { namespace m { enum { k = 3 }; const int j = 4; } }
int go() { printf("%d %d %d %d\n", q::m::k, q::m::j, ::n5::m::k, m::j); return 0; }
}
namespace n6 {
enum m { k = 1 }; namespace q { enum { k = 3 }; }
int go() { printf("%d %d %d\n", q::k, ::n6::m::k, m::k); return 0; }
}
namespace n7 {
enum m { j = 2 }; namespace q { const int j = 4; }
int go() { printf("%d %d %d\n", q::j, ::n7::m::j, m::j); return 0; }
}
namespace n8 {
typedef struct { int a; } A; typedef struct { long b; } B; typedef struct { int a; } C;
int f(A d) { return d.a; } int f(B d) { return (int) d.b + 10; } int f(C c) { return c.a + 100; } int g(A, int) { return 1; } int g(B, int) { return 2; } static int h(A *) { return 1; } static int h(B *) { return 2; } static int h(C &) { return 3; } static int h(A &) { return 4; }
int go() { A a{1}; B b{2}; C c{3}; printf("%d %d %d %d %d %d %d %d %d\n", f(a), f(b), f(c), g(a, 1), g(b, 1), h(&a), h(&b), h(c), h(a)); return 0; }
}
namespace n9 {
typedef enum { x1, x2 } E1; typedef enum { y1, y2 } E2; typedef union { int a; } U1; typedef union { int a; } U2;
int f(E1) { return 1; } int f(E2) { return 2; } int f(U1) { return 3; } int f(U2) { return 4; } int f(int) { return 5; }
int go() { U1 u{1}; U2 v{2}; printf("%d %d %d %d %d\n", f(x1), f(y2), f(u), f(v), f(3)); return 0; }
}
int main() {
  printf("1: "); printf("= %d\n", n1::go());
  printf("2: "); printf("= %d\n", n2::go());
  printf("3: "); printf("= %d\n", n3::go());
  printf("4: "); printf("= %d\n", n4::go());
  printf("5: "); printf("= %d\n", n5::go());
  printf("6: "); printf("= %d\n", n6::go());
  printf("7: "); printf("= %d\n", n7::go());
  printf("8: "); printf("= %d\n", n8::go());
  printf("9: "); printf("= %d\n", n9::go());
  return 0;
}
