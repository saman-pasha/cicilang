#include <typeinfo>
struct B { virtual ~B() {} int k; B &operator=(int) { return *this; } B *me() { return this; } };
struct P { int k; };
B &rb(); B *pb(); P &rp(); B vb();
const char *f(B &b, B *p, P q, int i) {
  const char *a = typeid(b).name();
  a = typeid(*p).name();
  a = typeid(rb()).name();
  a = typeid(*pb()).name();
  a = typeid(*p++).name();
  a = typeid(rp()).name();
  a = typeid(vb()).name();
  a = typeid(b = 3).name();
  a = typeid(*b.me()).name();
  a = typeid(q = P{1}).name();
  a = typeid((rb(), b)).name();
  a = typeid(p[0]).name();
  a = typeid(static_cast<B &&>(b)).name();
  a = typeid(i ? b : *p).name();
  return a;
}
template <class T> const char *g(T *t) { return typeid(*t->me()).name(); }
const char *h(B *p) { return g(p); }
const char *k(P *p, int *q) { const char *a = typeid(*p++).name(); return typeid(*q++).name(); }
