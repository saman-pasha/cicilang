extern "C" int printf(const char *, ...);
struct B { union { int x = 3; char c; } un; int x; B() : x(4) {} B(int) {} }; struct D { struct { int a = 5, b; } s; int z; D() : z(1) {} }; struct E { union { int x = 7; char c; } un; int y; }; struct F { union { int w = 8; }; int w2; F() : w2(1) {} };
int main() { B c, d(1); D e; E f; E g{{}, 2}; F h; printf("%d %d %d %d %d %d %d\n", c.un.x, c.x, d.un.x, e.s.a, f.un.x, g.un.x, h.w); return 0; }
