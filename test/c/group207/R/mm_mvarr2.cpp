extern "C" int printf(const char *, ...);
int c, m, d; struct T { int v; T(int x) : v(x) { if (x == 99) throw 1; } T(const T &o) : v(o.v) { c++; } T(T &&o) : v(o.v) { m++; o.v = 0; } ~T() { d++; } };
struct Ag { T t; int k; int s() const { return t.v * 10 + k; } }; struct Ag2 { Ag a; T u; }; void r(const char *w, int v) { printf("%s %d c%d m%d d%d\n", w, v, c, m, d); c = m = d = 0; }
struct C { int z; Ag arr[2]; int e; C(int p) : z(p), arr{{T(p), z}, {T(p + 1), 3}}, e(arr[1].s()) {} }; struct E { Ag2 b[2] = {{{T(1), 2}, 3}, {{4, 5}, T(6)}}; int q = b[0].a.s() + b[1].u.v; };
struct H { Ag g[3]; H(T &t) : g{{t, 1}, {static_cast<T &&>(t), 2}, {T(5), 3}} {} };
int main() { { C x(7); r("C", x.arr[0].s() + x.arr[1].s() + x.e); } r("Cd", 0); { E x; r("E", x.q); } r("Ed", 0); { T t(8); H h(t); r("H", h.g[0].s() * 100 + h.g[1].s() * 10 + h.g[2].s() + t.v); } r("Hd", 0); try { C x(98); r("no", 0); } catch (int e) { r("catch", e); } return 0; }
