#include <cstdio>
struct S { S() : k(4) {} S(const S &o) : k(o.k + 1) {} S(S &&o) : k(o.k) { o.k = 0; } S &operator=(const S &o) { k = o.k + 10; return *this; } S &operator=(S &&o) { k = o.k; o.k = -1; return *this; } ~S() { std::printf("~S %d\n", k); } int k; };
struct B { B() : b(1) {} B(const B &o) : b(o.b * 2) {} B &operator=(const B &o) { b = o.b * 3; return *this; } int b; };
struct N : B { N(); ~N(); N(const N &); N(N &&); N &operator=(const N &); N &operator=(N &&); S s; S a[2]; int j{2}; const char *t = "t"; };
N::N() = default;
N::~N() = default;
N::N(const N &) = default;
N::N(N &&) = default;
N &N::operator=(const N &) = default;
N &N::operator=(N &&) = default;
template <class T> struct T1 { T1(); ~T1(); T1(const T1 &); T1 &operator=(const T1 &); T x{}; struct In { In(); int q = 6; }; };
template <class T> T1<T>::T1() = default;
template <class T> T1<T>::~T1() = default;
template <class T> T1<T>::T1(const T1 &) = default;
template <class T> T1<T> &T1<T>::operator=(const T1 &) = default;
template <class T> T1<T>::In::In() = default;
namespace q { struct P { P(); P(int); virtual ~P(); virtual int v() const; P &operator=(const P &); int z = 5; struct Q { Q(); int w = 8; }; }; }
q::P::P() = default; q::P::P(int k) : z(k) {} q::P::~P() = default; int q::P::v() const { return z; } q::P &q::P::operator=(const q::P &) = default; q::P::Q::Q() = default;
struct R : q::P { int v() const override { return z + 1; } };
union U { int i; double d; U(); U(const U &); U &operator=(const U &); };
U::U() = default; U::U(const U &) = default; U &U::operator=(const U &) = default;
void show(const char *w, const N &n) { std::printf("%s %d %d %d %d %d %s\n", w, n.b, n.s.k, n.a[0].k, n.a[1].k, n.j, n.t); }
int main() {
  N n; show("n", n); N m = n; show("m", m); N o = static_cast<N &&>(m); show("o", o); show("m", m); m = n; show("m", m); n = static_cast<N &&>(o); show("n", n); show("o", o);
  T1<S> t; T1<S> u = t; t = u; std::printf("%d %d %d\n", t.x.k, u.x.k, T1<int>::In().q);
  q::P p, r(3); p = r; R rr; const q::P &pr = rr; std::printf("%d %d %d\n", p.v(), pr.v(), q::P::Q().w);
  U a; a.d = 2.5; U b = a; U c; c = b; std::printf("%.1f\n", c.d);
}
