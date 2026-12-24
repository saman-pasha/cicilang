#include <cstdio>
#include <utility>
struct R { int id; R(int i) : id(i) { std::printf("make %d ", id); } R(const R &o) : id(o.id + 10) { std::printf("copy %d ", id); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; std::printf("move %d ", id); } ~R() { std::printf("dtor %d ", id); } };
R get(int k) { return R(k); }
template<class A> struct L { A v; template<class U> L(int, U &&u) : v(std::forward<U>(u)) {} }; template<class A> struct M { A v; template<class U> explicit M(U &&u) : v(std::forward<U>(u)) {} };
template<class A> L<A> *mk(A &&a) { return new L<A>(0, static_cast<A>(std::forward<A>(a))); }
int main() { L<R> *p = mk(get(1)); std::printf("got %d\n", p->v.id); delete p; std::printf("\n"); { L<R> l(0, get(2)); std::printf("got %d\n", l.v.id); } std::printf("\n"); { M<R> m(get(3)); std::printf("got %d\n", m.v.id); } std::printf("\n"); M<R> *q = new M<R>(get(4)); std::printf("%d\n", q->v.id); delete q; std::printf("\n"); return 0; }
