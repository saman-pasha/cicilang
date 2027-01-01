extern "C" int printf(const char *, ...);
namespace c0 {
struct S { int v; S(int a) : v(a) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("-%d ", v); } }; S mk(int x) { return S(x); } const S cmk(int x) { return S(x); }
int run(int n) { S q(9); bool c = n > 0; { S &&r = c ? static_cast<S &&>(mk(1)) : static_cast<S &&>(q); printf("r%d ", r.v); } { const S &r = c ? static_cast<const S &>(mk(2)) : q; printf("r%d ", r.v); } { S &&r = static_cast<S &&>(mk(3)); printf("r%d ", r.v); } { S &&r = !c ? static_cast<S &&>(mk(1)) : static_cast<S &&>(q); printf("r%d ", r.v); } return 0; }
}
namespace c1 {
struct S { int v; S(int a) : v(a) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("-%d ", v); } }; S mk(int x) { return S(x); } const S cmk(int x) { return S(x); }
template <class T> int k(T &&) { return 1; } template <class T> int k(const T &&) { return 2; }
int run(int n) { bool c = n > 0; int a = k(static_cast<const S>(mk(1))), b = k((const S)mk(1)), d = k(c ? cmk(3) : mk(4)); printf("%d%d%d ", a, b, d); S x = c ? cmk(5) : mk(6); S y = c ? cmk(5) : cmk(6); S z = !c ? cmk(5) : mk(6); return x.v + y.v + z.v; }
}
namespace c2 {
struct T { int v; T(int a = 0) : v(a) { printf("+%d ", v); } T(const T &o) : v(o.v) { printf("c%d ", v); } ~T() { printf("-%d ", v); } }; const T &g(const T &t) { return t; }
int run() { T *p = new T[3]{g(T(1)), g(T(5))}; printf("| "); delete[] p; T *q = new T[2]{T(7), 8}; printf("| "); delete[] q; int *z = new int[2]{g(T(1)).v, g(T(2)).v}; printf("| %d ", z[1]); delete[] z; T a[2] = {g(T(1)), g(T(5))}; printf("| "); return 0; }
}
namespace c3 {
struct S { int v; S(int a) : v(a) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("-%d ", v); } }; S mk(int x) { return S(x); } struct D : S { int k; D(int a) : S(a), k(a) {} }; int nop() { return 0; }
int f(int n) { S q(9); D d(3); bool c = n > 0; const int &i = c ? static_cast<S &&>(mk(1)).v : q.v; const int &j = c ? mk(2).v : q.v; S &&t = !c ? static_cast<S &&>(S(4)) : n > 1 ? static_cast<S &&>(d) : static_cast<S &&>(D(5)); const S &u = (nop(), c ? static_cast<const S &>(mk(6)) : q); printf("| "); return i + j + t.v + u.v; }
int run() { int a = f(0); printf("\n"); a += f(1); printf("\n"); a += f(2); for (const S &r = a ? static_cast<const S &>(mk(7)) : mk(8); a > 100;) break; if (const int &z = a ? mk(8).v : a) printf("%d ", z); return a; }
}
namespace c4 {
struct S { int v; S(int a) : v(a) { printf("+%d ", v); } S(const S &o) : v(o.v) { printf("c%d ", v); } ~S() { printf("-%d ", v); } int w() const { return v; } }; S mk(int x) { return S(x); } int k(const S &s) { return s.v; }
int run() { int a = k(1), b = k(mk(2)) + a, *p = &a, c[2] = {k(3), k(4)}; S x = mk(5), y(x), z = S(k(6)); const S &r = mk(7), &q = r; int d = a, e = mk(8).w(); printf("| %d %d %d %d ", a, b, *p, c[1] + e + d + q.v); for (int i = k(1), j = k(2); i < j; ++i) printf("i "); return 0; }
}
namespace c5 {
struct T { int v; T(int a = 0) : v(a) { printf("+%d ", v); } T(const T &o) : v(o.v) { if (v == 9) throw 1; printf("c%d ", v); } ~T() { printf("-%d ", v); } }; const T &g(const T &t) { return t; } int h(const T &t) { return t.v; } T mk(int a) { return T(a); } int n = 1;
struct A { T a; int k; }; 
int run() { T *p = n ? new T[2]{g(T(1)), mk(5)} : 0; printf("| "); delete[] p; int *z = n > 1 ? new int[1]{h(T(3))} : new int[2]{h(T(1)), h(T(2))}; printf("| %d ", z[1]); delete[] z; T a[1] = {h(T(4))}; T *q = new T[2]{{g(T(1)).v}, {h(T(3))}}; printf("| "); delete[] q; A *y = new A[2]{{g(T(6)), h(T(7))}, {8, 8}}; printf("| "); delete[] y; 
 int *u = new (int[2]){h(T(1)), h(T(2))}; int r = u[0]; delete[] u; return r; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run(argc));
  printf(" = %d\n", c1::run(argc));
  printf(" = %d\n", c2::run());
  printf(" = %d\n", c3::run());
  printf(" = %d\n", c4::run());
  printf(" = %d\n", c5::run());
}
