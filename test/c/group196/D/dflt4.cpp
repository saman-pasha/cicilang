// ... a default member initializer's: the class's member, member function, static member and enumerator beside a constructor's parameter and a function's local (1.6.196)
extern "C" int printf(const char *, ...);
int x = 5; int g(int a) { return a + 100; }
struct S { int x; int y = x; int z = get(); int w = k; static int k; int get() { return x * 2; } S(int x) : x(1) { } S(int y, int get, int k) : x(y + get + k) { } }; int S::k = 8;
struct A { int a; int b = a; int c = g(a); int d = x; };
struct B { enum { SE = 17 }; int v = SE; int u = SE + 1; B() { } B(int SE) { } };
struct D : A { int e = b; };
int main() { S s(3), t(1, 2, 3); printf("%d %d %d %d, %d %d %d %d\n", s.x, s.y, s.z, s.w, t.x, t.y, t.z, t.w);
  { int a = 7, x = 1, b = 9; int g = 2; A p{1}; A q = { 2 }; A *r = new A{3}; printf("%d %d %d, %d %d %d, %d %d %d %d\n", p.b, p.c, p.d, q.b, q.c, q.d, r->b, r->c, r->d, g + a + x + b); delete r; }
  int SE = 1; B b1, b2(4); printf("%d %d %d %d %d\n", b1.v, b1.u, b2.v, b2.u, SE); return 0; }
