#include <memory>
class K { int k; K(int k) : k(k) {} K(const K &o) : k(o.k) {} public: static K mk(int a) { return K(a); } static K &one() { static K x(1); return x; } int s() const { return k; } };
int f1() { K k = K::mk(1); return k.s(); }
int f2() { K k = K::one(); return k.s(); }
class M { int k; M(int k) : k(k) {} public: M(const M &o) : k(o.k) {} static M mk(int a) { return M(a); } int s() const { return k; } };
int f3() { M m = M::mk(1); M n = m; M o(m); M *p = new M(m); delete p; return m.s() + n.s() + o.s(); }
int f4() { M m(3); return m.s(); }
int f5() { M m = 3; return m.s(); }
class P { int k; P(int k) : k(k) {} public: static std::unique_ptr<P> mk() { return std::unique_ptr<P>(new P(2)); } int s() const { return k; } static P *raw() { return new P(4); } };
int f6() { auto p = P::mk(); auto q = P::raw(); P c = *q; delete q; return p->s() + c.s(); }
