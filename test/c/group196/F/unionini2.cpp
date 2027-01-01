extern "C" int printf(const char *, ...);
struct A { union { int x; char c; } un; struct { int y; int q; } st; int x; int y; A() : x(5), y(6) {} A(int k) : un{k}, st{k, 1}, x(k + 1), y(k + 2) {} };
struct B { union { int x = 3; char c; } un; int x = 4; B() {} B(int) : x(9) {} }; struct C { union { int a; char b; } u1; union { long d; short e; }; int a, d2; C(int k) : u1{.b = (char) k}, e((short) (k + 1)), a(k + 2), d2(0) {} };
A ga; int main() { A a, b(10); printf("%d %d %d %d\n", a.x, a.y, ga.un.x, ga.st.y); printf("%d %d %d %d %d\n", b.un.x, b.st.y, b.st.q, b.x, b.y); B c, d(1); printf("%d %d %d %d\n", c.un.x, c.x, d.un.x, d.x); C e(20); printf("%d %d %d\n", e.u1.b, e.e, e.a); A f = b; f.un.c = 'z'; A g(f); printf("%d %d\n", g.un.c, g.st.y); return 0; }
