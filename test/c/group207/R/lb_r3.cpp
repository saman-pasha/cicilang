#include <cstdio>
#include <utility>
#include <type_traits>
namespace n1 {
struct Se { unsigned long p; int k; Se(int k) : p((unsigned long)this), k(k) { } Se(const Se &o) : p((unsigned long)this), k(o.k) { puts("copy"); } Se(Se &&o) : p((unsigned long)this), k(o.k) { puts("move"); } ~Se() { } bool ok() const { return p == (unsigned long)this; } };
Se mk(int k) { return Se(k); } Se two(int k) { return mk(k); } Se th(int k) { if (k > 3) return two(k); return mk(k); } Se co(int k) { return k ? mk(k) : Se(3); } struct M { Se f(int k) { return mk(k); } static Se g(int k) { return two(k); } Se operator()(int k) const { return mk(k); } };
template <class F> decltype(auto) ap(F &&f, int k) { return static_cast<F &&>(f)(k); } template <class F> auto aq(F f, int k) { return f(k); } template <class F> auto ar(F f, int k) -> decltype(f(k)) { return f(k); }
int go() { Se a = mk(1), b = two(2), c = th(3), d = th(4), e = co(1), f = co(0); M m; Se g = m.f(1), h = M::g(2), i = m(3); printf("%d%d%d%d%d%d%d%d%d\n", a.ok(), b.ok(), c.ok(), d.ok(), e.ok(), f.ok(), g.ok(), h.ok(), i.ok());
  Se (*fp)(int) = mk; Se j = fp(1); Se (&fr)(int) = two; Se k = fr(1); Se l = ap(mk, 1); Se n = ap(fp, 2); Se o = ap(m, 3); Se p = aq(mk, 4); Se q = ar(mk, 5); Se r = ar(M(), 6); auto lam = [](int k) { return two(k); }; Se s = lam(1); Se t = aq(lam, 2); Se u(mk(1)); Se v{ two(2) }; Se w = Se(mk(3)); Se *x = new Se(mk(4)); Se (M::*mp)(int) = &M::f; Se y = (m.*mp)(3);
  printf("%d%d%d%d%d%d%d%d %d%d %d%d%d%d%d\n", j.ok(), k.ok(), l.ok(), n.ok(), o.ok(), p.ok(), q.ok(), r.ok(), s.ok(), t.ok(), u.ok(), v.ok(), w.ok(), x->ok(), y.ok()); delete x; return 0; }
}
namespace n2 {
struct Se { unsigned long p; int k; Se(int k) : p((unsigned long)this), k(k) { } Se(const Se &o) : p((unsigned long)this), k(o.k) { puts("copy"); } Se(Se &&o) : p((unsigned long)this), k(o.k) { puts("move"); } ~Se() { printf("~%d ", k); } bool ok() const { return p == (unsigned long)this; } Se &operator=(const Se &o) { k = o.k; return *this; } };
Se mk(int k) { return Se(k); } Se m2(int k) { return mk(k + 10); } typedef Se (*FP)(int); FP tab[2] = { mk, m2 }; struct O { FP f; Se mem; Se (*const g)(int); }; FP get(int i) { return tab[i]; } bool by(Se s) { return s.ok(); } struct H { Se a; Se b; H(FP f) : a(f(1)), b(f(2)) { } }; struct A2 { Se x; Se y = tab[1](3); };
template <class T> struct Box { T t; template <class F> Box(F f) : t(f(5)) { } }; Se glob = tab[0](77); struct St { static inline Se s = tab[1](8); };
struct Q { Se run(int k) const { return mk(k); } virtual Se vr(int k) { return tab[0](k); } virtual ~Q() { } }; struct R : Q { Se vr(int k) override { return get(1)(k); } };
int go() { FP fp = mk; bool c = true; Se a = c ? fp(1) : m2(2); Se b = tab[1](3); O o{ m2, fp(4), mk }; Se d = o.f(5), e = o.g(6); Se f = get(0)(7); Se g = (*fp)(8); Se h = (**tab)(9); printf("%d%d%d%d%d%d%d%d\n", a.ok(), b.ok(), o.mem.ok(), d.ok(), e.ok(), f.ok(), g.ok(), h.ok());
  Se arr[2] = { fp(1), tab[1](2) }; H hh(fp); A2 a2{ fp(6) }; Box<Se> bx(fp); auto l = [s = fp(7)]() { return s.ok(); }; Se *n = new Se(fp(8)); printf("%d%d %d%d %d%d %d %d %d %d %d%d\n", arr[0].ok(), arr[1].ok(), hh.a.ok(), hh.b.ok(), a2.x.ok(), a2.y.ok(), bx.t.ok(), l(), n->ok(), by(fp(9)), glob.ok(), St::s.ok()); delete n;
  R r; Q *q = &r; Se (Q::*pm)(int) const = &Q::run; Se (Q::*pv)(int) = &Q::vr; Se i = (r.*pm)(1), j = (q->*pv)(2), m = q->vr(3); static Se st = fp(4); const Se &cr = fp(5); Se &&rr = tab[0](6); try { throw fp(7); } catch (Se &x) { printf("%d ", x.ok()); } for (Se s = fp(8); s.k < 10; s.k++) printf("%d", s.ok()); Se t = (puts("z"), fp(9)); a = fp(3);
  printf("%d%d%d%d%d%d%d %d\n", i.ok(), j.ok(), m.ok(), st.ok(), cr.ok(), rr.ok(), t.ok(), a.ok()); Se u = [&](int k) { return tab[1](k); }(3); Se v = [&](int k) -> Se { if (k) return fp(k); return Se(1); }(3); printf("%d%d\n", u.ok(), v.ok()); return 0; }
}
namespace n3 {
struct Se { unsigned long p; int k; Se(int k) : p((unsigned long)this), k(k) { } Se(const Se &o) : p((unsigned long)this), k(o.k) { } ~Se() { } bool ok() const { return p == (unsigned long)this; } };
struct Q { Se run(int k) const { return Se(k); } Se r2(int k) { return Se(k); } virtual Se vr(int k) { return Se(k); } virtual ~Q() { } };
int go() { Q r; Se (Q::*pm)(int) const = &Q::run; Se (Q::*p2)(int) = &Q::r2; Se i = (r.*pm)(1); Se j = (r.*p2)(1); return i.ok() * 10 + j.ok(); }
}
namespace n4 {
struct FR { }; struct Rg { typedef int value_type; }; template <class T> struct less { };
template <class T, class C, class Cmp> struct PQ { int k; PQ(const Cmp &, const C &) : k(1) { } template <class R> PQ(FR, R &&, const Cmp &c = Cmp()) : k(2) { } };
template <class Cmp, class C> PQ(Cmp, C) -> PQ<typename C::value_type, C, Cmp>; template <class R, class Cmp = less<typename R::value_type>> PQ(FR, R, Cmp = Cmp()) -> PQ<typename R::value_type, R, Cmp>;
int go() { Rg r; PQ q(FR{}, r); PQ p(less<int>(), r); return q.k * 10 + p.k; }
}
namespace n5 {
struct FR { }; struct Rg { typedef int value_type; }; template <class T> struct less { }; template <class T> struct rr { typedef T t; }; template <class T> struct rr<T &> { typedef T t; };
template <class T, class C, class Cmp> struct PQ { int k; PQ(const Cmp &, const C &) : k(1) { } template <class R> PQ(FR, R &&, const Cmp &c = Cmp()) : k(2) { } };
template <class Cmp, class C> PQ(Cmp, C) -> PQ<typename C::value_type, C, Cmp>; template <class R, class Cmp = less<typename rr<R>::t::value_type>> PQ(FR, R &&, Cmp = Cmp()) -> PQ<typename rr<R>::t::value_type, typename rr<R>::t, Cmp>;
int go() { Rg r; PQ q(FR{}, r); PQ p(less<int>(), r); const FR f; PQ s(f, r); return q.k * 100 + p.k * 10 + s.k; }
}
namespace n6 {
template <class T> void p() { puts(__PRETTY_FUNCTION__); }
struct FR { }; struct Rg { typedef int value_type; }; template <class T> struct less { };
template <class T, class C, class Cmp> struct PQ { int k; PQ(const Cmp &, const C &) : k(1) { } template <class R> PQ(FR, R &&, const Cmp &c = Cmp()) : k(2) { } };
template <class Cmp, class C> PQ(Cmp, C) -> PQ<typename C::value_type, C, Cmp>; template <class R, class Cmp = less<typename R::value_type>> PQ(FR, R, Cmp = Cmp()) -> PQ<typename R::value_type, R, Cmp>;
template <class T, int N> struct W { T t; W(T t, int = 0) : t(t) { } }; template <class T> W(T) -> W<T, 1>; template <class T> W(T *) -> W<T *, 2>; template <class T> W(T, int) -> W<T, 3>; W(double) -> W<double, 4>; template <class T> W(T, long) -> W<T, 5>; template <class T> W(const T *) -> W<const T *, 6>;
int go() { Rg r; PQ q(FR{}, r); p<decltype(q)>(); PQ u(less<int>(), r); p<decltype(u)>(); int i = 0; const int ci = 0; W a(1); p<decltype(a)>(); W b(&i); p<decltype(b)>(); W c(1, 2); p<decltype(c)>(); W d(2.5); p<decltype(d)>(); W e(1, 2L); p<decltype(e)>(); W f(&ci); p<decltype(f)>(); W g('c'); p<decltype(g)>(); return 0; }
}
namespace n7 {
template <class K> struct F { template <class... A> int e(A &&...a) { if constexpr ((std::is_same_v<std::remove_cvref_t<A>, K> && ...)) return 1; else return 2; } };
int go() { F<int> f; return f.e(5) * 10 + f.e(2L); }
}
namespace n8 {
template <class K> struct F { template <class... A> int e(A &&...a) { if constexpr (sizeof...(a) == 1) return 1; else return 2; } };
int go() { F<int> f; return f.e(5) * 10 + f.e(2L, 3); }
}
namespace n9 {
template <class K> struct F { template <class... A> int e(A &&...a) { if constexpr (sizeof...(a) == 1 && (std::is_same_v<A, K> && ...)) return 1; else return 2; } };
int go() { F<int> f; return f.e(5) * 10 + f.e(2L); }
}
namespace n10 {
template <class K> struct F { template <class... A> int e(A &&...a) { if constexpr (sizeof...(a) == 1 && (std::is_same_v<std::remove_cvref_t<A>, K> && ...)) return 1; else return K(static_cast<A &&>(a)...); } };
int go() { F<int> f; return f.e(5) * 10 + f.e(2L); }
}
namespace n11 {
template <class K> struct F { template <class... A> int e(A &&...a) { return K(static_cast<A &&>(a)...); } };
int go() { F<int> f; return f.e(5) * 10 + f.e(2L) + f.e(); }
}
namespace n12 {
template <class K, class... A> int e(A &&...a) { return K(static_cast<A &&>(a)...); }
int go() { return e<int>(5) * 10 + e<int>(2L) + e<int>(); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
}
