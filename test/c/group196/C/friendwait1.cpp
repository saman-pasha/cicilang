extern "C" int printf(const char *, ...);
template <class D> struct Eq { friend bool operator!=(const D &a, const D &b) { return !(a == b); } friend bool operator>(const D &a, const D &b) { return b < a; } friend D operator+(D a, const D &b) { a += b; return a; } friend int twice(const D &d) { return 2 * val(d); } };
struct Pt : Eq<Pt> { int x; Pt(int a) : x(a) {} friend bool operator==(const Pt &a, const Pt &b) { return a.x == b.x; } bool operator<(const Pt &o) const { return x < o.x; } Pt &operator+=(const Pt &o) { x += o.x; return *this; } friend int val(const Pt &p) { return p.x; } };
template <class T> struct Vec : Eq<Vec<T>> { T v[2]; Vec(T a, T b) : v{ a, b } {} Vec &operator+=(const Vec &o) { v[0] += o.v[0]; v[1] += o.v[1]; return *this; } friend bool operator==(const Vec &a, const Vec &b) { return a.v[0] == b.v[0] && a.v[1] == b.v[1]; } friend bool operator<(const Vec &a, const Vec &b) { return a.v[0] < b.v[0]; } friend int val(const Vec &a) { return (int)a.v[1]; } };
struct Holder { Pt p; struct In : Eq<In> { int k = 3; friend bool operator==(const In &a, const In &b) { return a.k == b.k; } friend bool operator<(In a, In b) { return a.k < b.k; } In &operator+=(const In &o) { k += o.k; return *this; } friend int val(const In &i) { return i.k; } } in; Holder() : p(4) {} };
int main() {
  Pt a(1), b(2); printf("%d %d %d %d %d\n", a != b, a > b, (a + b).x, twice(b), a.x); Vec<double> c(1.5, 2), d(1, 2); printf("%d %d %g %d\n", c != d, c > d, (c + d).v[0], twice(c)); Vec<int> e(1, 2); printf("%d\n", (e + e).v[1]);
  Holder h, g; h.in += g.in; printf("%d %d %d %d\n", h.in != g.in, h.in > g.in, twice(h.in), (h.in + g.in).k);
}
