// built by cicilang++: W and E, whose tables hold the covariant thunks of their overrides, and calls through clang++'s table of D
#include "covthunks.h"
#include <cstdio>
W *W::mk() const { W *p = new W(*this); p->w += 1; return p; }
int W::vid() const { return v * 10 + w; }
E *E::clone() const { E *p = new E(*this); p->e += 2; return p; }
int E::id() const { return b * 1000 + e; }
int main() {
  B *b = helper_make_d(); B *c = b->clone(); std::printf("%d %d ", b->id(), c->id());
  delete c; delete b;
  W w; const V *v = &w; std::printf("%d ", helper_use_w(v));
  V *m = v->mk(); std::printf("%d ", m->vid()); delete m;
  E e; const B *eb = &e; std::printf("%d ", helper_use_e(eb));
  B *ec = eb->clone(); std::printf("%d\n", ec->id()); delete ec;
  return 0;
}
