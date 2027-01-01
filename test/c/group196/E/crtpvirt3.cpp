#include <stdio.h>
struct Ev { virtual int run(int) = 0; virtual ~Ev() {} };
template <class D> struct Mix : Ev { int f; Mix(int f) : f(f) {} int run(int q) override { return static_cast<D *>(this)->calc(f + q); } friend int peek(const Mix &m) { return m.f; } };
template <class F> int at(int q, F f) { struct L : Mix<L> { F g; L(F g) : Mix<L>(100), g(g) {} int calc(int k) { return g(k); } }; L x(f); Ev &e = x; return e.run(q) + peek(x) * 1000; }
template <class T> struct Holder { struct In : Mix<In> { T t; In(T t) : Mix<In>(3), t(t) {} int calc(int k) { return k * t; } }; In in; Holder(T t) : in(t) {} };
int main() { int f = 9, m = 4; printf("%d\n", at(2, [=](int q) { return q + f; })); Holder<int> h(m); Ev &e = h.in; printf("%d %d\n", e.run(2), peek(h.in)); }
