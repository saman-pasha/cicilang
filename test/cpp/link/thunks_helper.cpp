// built by clang++: TY's and TZ's members and RX's and RW's, the main unit's thunks named by TY's and TZ's tables (thunks.h)
#include "thunks.h"
TY::TY() { tnote(static_cast<TB2 *>(this)->g()); }
TY::~TY() { tnote(y); }
TZ::TZ() { tnote(static_cast<TV *>(this)->h()); }
TZ::~TZ() { tnote(z); }
int RX::g() const { return 80 + x; }
RX::~RX() { tnote(x); }
RW::RW() { tnote(static_cast<TV *>(this)->h()); }
int RW::h() const { return 100 + w; }
RW::~RW() { tnote(w); }
TB2 *make_ry() { return new RY; }
TV *make_rz() { return new RZ; }
void helper_run() {
  TB2 *b = new TY; tnote(b->g()); delete b;
  TV *v = new TZ; tnote(v->h()); delete v;
  TB2 *c = new TX; tnote(c->g()); delete c;
  TV *w = new TW; tnote(w->h()); delete w;
}
