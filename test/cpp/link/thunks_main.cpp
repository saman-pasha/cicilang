// built by cicilang++: TX's and TW's overrides and destructors; main prints what the units noted (thunks.h)
#include <cstdio>
#include "thunks.h"
int tlog[64];
int tn;
int TX::g() const { return 30 + x; }
TX::~TX() { tnote(x); }
TW::TW() { tnote(static_cast<TV *>(this)->h()); }
int TW::h() const { return 60 + w; }
TW::~TW() { tnote(w); }
int main() {
  helper_run();
  tnote(-1);
  TB2 *b = make_ry(); tnote(b->g()); delete b;
  TV *v = make_rz(); tnote(v->h()); delete v;
  TB2 *c = new RY; tnote(c->g()); delete c;
  for (int i = 0; i < tn; i++) std::printf("%d%c", tlog[i], i + 1 < tn ? ' ' : '\n');
  return 0;
}
