#include <cstdio>
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; struct C : virtual A { }; struct Dd : B { }; template <class T> struct Tm { T t; operator T &() { return t; } }; template <class T> struct Td : Tm<T> {};
void a(A &x) { x.a = 1; } void ti(Tm<int> &t) { t.t++; }
struct W { A x; operator A &() { return x; } }; struct Mv { Mv() {} Mv(Mv &&) {} }; void mv(Mv &) {}
A &mk() { static B b; return b; } template <class T> void g(T &t) { a(t); } B arr[2];
struct M { mutable A m; A n; void k() const { a(m); } A *p; void z() const { a(*p); } A &r; M(A &x) : p(&x), r(x) {} void y() const { a(r); } };
struct It { int i; It &operator++() { ++i; return *this; } It operator++(int) { It o = *this; ++i; return o; } }; void it(It &x) { x.i += 10; }
template <class T> struct Holder { T v; Holder(T &x) : v(x) {} T &get() { return v; } const T &cget() const { return v; } };
int ov(A &) { return 1; } int ov(const A &) { return 2; } int ov(A &&) { return 3; }
int main() {
  B b; C c; Dd d; a(b); a(c); a(d); a(static_cast<A &>(b)); a(mk()); a(*&b); a(arr[1]); W w; a(w); g(b); g(d);
  Tm<int> t{3}; ti(t); Td<int> td; td.t = 4; ti(td); Mv m; mv(m); M mm(b); mm.k(); mm.z(); mm.y();
  auto l = [&] { a(b); };
 l();
 auto l2 = [b]() mutable { a(b); return b.a; };
  a(b = d);
 a(d.b ? b : b);
 A *pa = &b;
 a(dynamic_cast<B &>(*pa));
 for (B &x : arr) a(x);
  It x{0};
 it(++x);
 it(x);
 Holder<It> h(x);
 it(h.get());
 const A ca = b;
 const B cb = b;
 B &&rr = B();
 a(rr);
 A &q = b;
 a(q);
  printf("%d %d %d %d %d %d\n", l2(), t.t, td.t, b.a, x.i, h.cget().i);
  printf("%d %d %d %d %d %d %d\n", ov(b), ov(ca), ov(cb), ov(B()), ov(mk()), ov(static_cast<const A &>(b)), ov(rr));
}
