extern "C" int printf(const char *, ...);
struct Node { int v; Node *next, *prev; Node(int k) : v(k), next(nullptr), prev(nullptr) {} };
struct Buf { unsigned n, cap; Buf(unsigned c) : n(0), cap(c + n) {} };
struct Mat { double m[4]; double det; Mat(double a, double b, double c, double d) : m{a, b, c, d}, det(m[0] * m[3] - m[1] * m[2]) {} };
struct Base { int k; Base(int x) : k(x) {} int twice() const { return 2 * k; } };
struct Der : Base { int a, b; Der(int x) : Base(x), a(k), b(twice() + a) {} Der() : Der(3) {} };
struct Obj { Base x; int y; const int &r; Obj(int q) : x(q), y(x.twice()), r(y) {} };
struct Dm { int a = 1, b = a + 1; int c{b + a}; Dm() {} Dm(int z) : a(z) {} };
struct Lm { int a; int b; Lm() : a([this] { return 5; }()), b([](int q) { return q + 1; }(a)) {} };
struct Un { union { int i; float f; }; int t; Un(int k) : i(k), t(i) {} };
struct Sz { int a; int b; Sz() : a(sizeof(b)), b(a) {} };
struct As { int a, b; As() : a(b = 4), b(b) {} };
int main() {
  Node n(1); Buf b(3); Mat m(1, 2, 3, 4); Der d; Obj o(5); Dm e, e2(5); Lm l; Un u(7); Sz s; As as;
  printf("%d %d %u %g %d %d %d %d %d %d %d %d %d %d\n", n.v, n.prev == nullptr, b.cap, m.det, d.a, d.b, o.r, e.c, e2.c, l.b, u.t, s.b, as.a, as.b);
}
