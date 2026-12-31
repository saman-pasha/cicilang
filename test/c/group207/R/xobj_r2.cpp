extern "C" int printf(const char *, ...);
struct W1 { int k; int f(this W1 &s, int a = 3) noexcept { return s.k + a; } int g1(this W1); template <class T> T h(this W1 s, T t) { return t; } template <class S> int u(this S &&s) { return s.k * 2; } auto d(this auto &&s) { return s.k * 3; } int rec(this const W1 &s, int n) { return n ? s.rec(n - 1) + 1 : 0; } };
struct X1 : W1 { int k = 9; };
int W1::g1(this W1 s) { return s.k + 100; }
int go1() { W1 w{2}; X1 x; const W1 c{5}; printf("%d %d %d %d %d %d %d %d %d %d\n", w.f(), w.g1(), w.h(1), w.u(), x.u(), W1{4}.u(), c.d(), x.d(), w.rec(4), (&w)->f(1)); return 0; }
template <class T> struct Y2 { T v; int g2(this Y2 s); int h(this const Y2 &s) { return s.v + 1; } template <class U> U m(this Y2 &s, U u) { return u + s.v; } };
template <class T> int Y2<T>::g2(this Y2 s) { return s.v; }
namespace n2 { struct Z2 { int k; int a(this Z2 &z) { return z.k; } int b2(this Z2 z, int i); operator bool(this Z2 z) { return z.k > 1; } bool operator==(this Z2 a, Z2 b2) { return a.k == b2.k; } int operator()(this Z2 z, int i) { return z.k * i; } int operator[](this Z2 z, int i) { return z.k - i; } }; }
int n2::Z2::b2(this Z2 z, int i) { return z.k + i; }
int go2() { Y2<int> y{3}; n2::Z2 z{4}, w{4}; int (*p)(n2::Z2 &) = &n2::Z2::a; printf("%d %d %d %d %d %d %d %d %d %d\n2", y.g2(), y.h(), y.m(2), z.a(), z.b2(2), z ? 1 : 0, z == w, z(3), z[1], p(z)); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
}
