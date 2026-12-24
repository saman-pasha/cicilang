extern "C" int printf(const char *, ...);
struct B { int z; B(int q = 4) : z(q) {} virtual int f() { return z; } virtual ~B() {} }; struct P { int w; };
struct : B { int a; int f() override { return a + z; } } x; typedef struct : public P { int k; } TD;
int main() { struct : B, private P { int q = 5; int s() { w = 3; return w + q + z; } } y; class : public P { int r; public: int g() { r = 2; return r + w; } } c; c.w = 6; struct { int : 3; int b : 4; } bf = {5};
  x.a = 2; TD t; t.w = 1; t.k = 2; B *p = &x; printf("%d %d %d %d %d %d\n", p->f(), y.s(), y.f(), c.g(), bf.b, t.w + t.k); }
