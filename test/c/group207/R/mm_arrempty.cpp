extern "C" int printf(const char *, ...);
int n; struct T { int v; T() : v(++n) {} T(int x) : v(x) {} }; struct U { T t; int k; }; struct W { int a = 5; int b; };
struct C1 { T a[2]; U b[2]; W w[2]; int i[2]; T m[2][2]; T x; C1() : a(), b(), w(), i(), m(), x() {} }; struct C2 { T a[2] = {7, 8}; C2() : a() {} }; struct C3 { T a[2]; C3() : a{} {} };
int main() { C1 c; printf("%d %d %d %d %d %d %d %d %d\n", c.a[0].v, c.a[1].v, c.b[1].t.v, c.b[1].k, c.w[1].a, c.w[1].b, c.i[1], c.m[1][1].v, c.x.v); C2 d; printf("%d\n", d.a[1].v); C3 e; printf("%d\n", e.a[1].v); return 0; }
