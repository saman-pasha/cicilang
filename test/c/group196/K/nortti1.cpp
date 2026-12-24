#include <typeinfo>
struct A { virtual ~A(); }; struct B : A { int b; };
B *g(A *a) {
  B *p = dynamic_cast<B *>(a);
  A *up = dynamic_cast<A *>(p);
  void *whole = dynamic_cast<void *>(a);
  return p ? p : static_cast<B *>(up);
}
const char *n(A &a) {
  return typeid(a).name();
}
bool same() { return typeid(int).before(typeid(long)); }
B &r(A &a) { return dynamic_cast<B &>(a); }
