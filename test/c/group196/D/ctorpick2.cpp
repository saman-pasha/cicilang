extern "C" int printf(const char *, ...);
struct In { struct tag { int n = 3; }; int v; In(tag t) : v(t.n) {} In(long) : v(8) {} template <class U> In(U &&u) : v(100 + (int) u) {} };
struct B : In { B() : In(tag()) {} B(int) : In(In::tag()) {} B(char) : In(5) {} B(int, int) : In(6L) {} };
template <class T> struct Bx { T v; Bx(T t) : v(t) {} template <class U> Bx(const Bx<U> &o) : v((T) o.v + 100) {} operator T() const { return v; } };
struct Base { int b = 2; }; struct Der : Base { int d = 3; };
struct S { int v; S(const Base &) : v(1) {} template <class U> S(const U &u) : v(2 + sizeof(u.d)) {} };
struct W { int v; W(double) : v(1) {} template <class U> W(U *) : v(2) {} W(const char *, int) : v(3) {} template <class U> W(U, long) : v(4) {} };
struct Y { int v; Y(double, int *) : v(1) {} template <class U> Y(long, U *p) : v(p->nothing) {} };
struct Z { struct tag { int k = 1; }; int v; Z(tag, long) : v(1) {} template <class U> Z(tag, U) : v(2) {} };
struct SB : S { SB(Der d) : S(d) {} SB(Base b, int) : S(b) {} };
int main() { In a = In(In::tag()); B b, c(1), d('c'), e(1, 1); printf("%d %d %d %d %d\n", a.v, b.v, c.v, d.v, e.v); Bx<int> i(4); Bx<double> f = i; Bx<int> g = i; printf("%d %d\n", (int) f.v, g.v);
  Der dd; Base bb; S s(dd), t(bb); SB u(dd), v(bb, 1); printf("%d %d %d %d\n", s.v, t.v, u.v, v.v); int q = 0; W w(&q), x(1), y("a", 1), z("a", 1L); printf("%d %d %d %d\n", w.v, x.v, y.v, z.v); Y yy(1, &q); Z z1(Z::tag(), 5), z2(Z::tag(), 5L); printf("%d %d %d\n", yy.v, z1.v, z2.v); return 0; }
