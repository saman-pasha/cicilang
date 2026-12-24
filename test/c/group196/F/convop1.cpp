extern "C" int printf(const char *, ...); struct X { int v; operator int() const { return v; } operator bool() const { return v > 2; } }; struct Pp { int *p; operator int *() const { return p; } };
namespace b1 {
int run() { int a[3] = {4, 5, 6}; Pp q{a}; printf("%d\n", *q); return 0; }
}
namespace b2 {
int run() { int a[3] = {4, 5, 6}; Pp q{a}; printf("%d\n", *(q + 2)); return 0; }
}
namespace b3 {
int run() { X x{3}; while (x) { x.v--; } do { x.v++; } while (!x); for (; x; x.v--) ; printf("%d %d\n", x.v, x ? 1 : 2); if (x) printf("y\n"); else printf("n\n"); return 0; }
}
namespace b4 {
struct Y { int v; operator int() const { return v; } }; int run() { Y x{3}; while (x) { x.v--; } do { x.v++; } while (!x); for (; x; x.v--) ; printf("%d %d\n", x.v, x ? 1 : 2); if (x) printf("y\n"); else printf("n\n"); return 0; }
}
namespace b5 {
int run() { int a[3] = {4, 5, 6}; Pp q{a}, z{nullptr}; printf("%d %d %d %d %d\n", *(2 + q), (int)((q + 1) - q), q == a, q != nullptr, z ? 1 : 0); if (q) printf("p"); if (!z) printf("z"); if (q && !z) printf("&"); *q = 9; q[1] = 8; printf("%d %d\n", a[0], a[1]); return 0; }
}
namespace b6 {
struct R { int *b, *e; operator int *() const { return b; } }; struct C { char c; operator char() const { return c; } }; int run() { int a[2] = {1, 2}; R r{a, a + 2}; for (int *p = r; p != r.e; ++p) printf("%d", *p); C c{'x'}; if (c == 'x') printf("%c", c + 1); switch (c) { case 'x': printf("X"); } printf("%d\n", c ? 3 : 4); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); b6::run(); return 0; }
