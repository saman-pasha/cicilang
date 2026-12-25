extern "C" int printf(const char *, ...);
struct P { int v; };
struct Q { int v; Q(int a, int b) : v(a * b) {} Q(const Q &o) : v(o.v + 100) {} };
struct C { int k; explicit operator P() const { return {k + 1}; } explicit operator Q() const { return Q(k, 2); } };
struct M { P p; Q q; M(const C &c) : p(c), q(c) {} };
struct N { Q q{C{9}}; };
template <class T> struct W { T v; template <class U> explicit operator W<U>() const { return W<U>{U(v)}; } };
template <class T> struct V { T v; V(T a) : v(a) {} V(const V &) = default; template <class U> explicit operator V<U>() const { return V<U>(U(v) + 1); } };
int main() {
    C c{4}; P p(c); Q q(c), q2{c}; M m(c); N n;
    printf("%d %d %d %d %d %d %d\n", p.v, p.v, q.v, q2.v, m.p.v, m.q.v, n.q.v);
    W<double> w{2.5}; W<long> l(w); auto l3 = static_cast<W<int>>(w); auto l4 = W<char>(w);
    V<double> v{2.5}; V<long> k(v), k2{v}; auto k3 = static_cast<V<int>>(v); auto k4 = V<short>(v); V<long> *k5 = new V<long>(v);
    printf("%ld %ld %d %d %ld %ld %d %d %ld\n", l.v, l.v, l3.v, l4.v, k.v, k2.v, k3.v, k4.v, k5->v); delete k5;
}
