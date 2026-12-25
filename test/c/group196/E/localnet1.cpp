extern "C" int printf(const char *, ...);
enum class Color : unsigned char { red, green = 5, blue };
struct Shape { virtual ~Shape() {} virtual double area() const = 0; virtual const char *name() const { return "shape"; } };
template <class F> int apply(F f, int n) { int s = 0; for (int i = 0; i < n; i++) s += f(i); return s; }
int counter() { struct Once { int n; Once() : n(100) {} int next() { return ++n; } }; static Once o; return o.next(); }
template <class T> struct Holder { T v; template <class U> struct Re { U u; T t; }; Re<char> re() const { struct Loc : Re<char> { Loc(T x) { this->u = 'z'; this->t = x; } }; return Loc(v); } };
int main() {
  struct Sq : Shape { double s; explicit Sq(double x) : s(x) {} double area() const override { return s * s; } const char *name() const override { return "sq"; } };
  struct Ci final : Shape { double r = 1; double area() const override { return 3 * r * r; } };
  Sq s1(2), s3(3); Ci s2; Shape *v[3] = {&s1, &s2, &s3}; double t = 0; for (Shape *p : v) { t += p->area(); printf("%s ", p->name()); } printf("%g\n", t);
  struct P { int x, y; P operator+(const P &o) const { return {x + o.x, y + o.y}; } bool operator==(const P &) const = default; int norm() const { return x * x + y * y; } };
  P a{1, 2}, b{3, 4}; P c = a + b; printf("%d %d %d %d\n", c.x, c.y, c.norm(), a == P{1, 2});
  enum Local { L0, L1 = 7, L2 }; enum class Sc { a, b = 9 }; int arr[L2 - L1 + 2] = {L0, L1, L2}; printf("%d %d %d\n", arr[2], (int) Sc::b, (int) sizeof arr);
  union U { int i; float f; unsigned char b[4]; } u; u.f = 1.0f; printf("%x %x\n", u.i, u.b[3]);
  struct Node { int v; Node *next; int sum() const { return v + (next ? next->sum() : 0); } }; Node n3{3, nullptr}, n2{2, &n3}, n1{1, &n2}; printf("%d\n", n1.sum());
  auto mk = [](int k) { struct Adder { int k; int operator()(int x) const { return x + k; } }; return Adder{k}; }; auto ad = mk(10); printf("%d %d\n", ad(5), apply(ad, 3));
  printf("%d %d\n", counter(), counter());
  struct Outer { struct Inner { int q; static int twice(int z) { return 2 * z; } } in; enum { K = 3 }; int f() { return in.q * K + Inner::twice(in.q); } }; Outer o{{5}}; printf("%d %d\n", o.f(), Outer::Inner::twice(4));
  Holder<int> h{42}; auto r = h.re(); printf("%c %d\n", r.u, r.t);
  Color col = Color::blue; switch (col) { case Color::red: printf("r\n"); break; case Color::blue: { struct S { int v = 6; } s; printf("b%d\n", s.v); break; } default: break; }
  struct A1 { int a = 1; int get() { return a; } }; struct B1 : A1 { int a = 2; int both() { return a * 10 + A1::a + A1::get(); } }; B1 bb; printf("%d %d\n", bb.both(), bb.A1::a);
  typedef struct { int m; } Anon; Anon an = {8}; struct { int w; } wv = {9}; printf("%d %d\n", an.m, wv.w);
  struct Bits { unsigned a : 3, b : 5; int : 0; signed c : 4; } bt = {7, 17, -3}; printf("%d %d %d %d\n", bt.a, bt.b, bt.c, (int) sizeof bt);
}
