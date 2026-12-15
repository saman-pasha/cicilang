// built by clang++: XT's and YD's and MD's constructors and destructors, KD built inline over the main unit's VTT (vtts.h)
#include "vtts.h"
XT::XT() { vnote(g2()); vnote(fc()); }
XT::~XT() { vnote(t); }
YD::YD() { vnote(fc()); vnote(static_cast<VD2 *>(this)->g2()); vnote(static_cast<VB *>(this)->fc()); }
YD::~YD() { vnote(fc()); vnote(static_cast<VD2 *>(this)->g2()); }
MD::MD() { vnote(static_cast<P2 *>(this)->f2()); }
void helper_run() {
  vnote(-1); { XT x; vnote(static_cast<VB *>(&x)->fc()); }
  vnote(-2); { KD k; vnote(k.key()); vnote(static_cast<VB *>(&k)->fc()); }
  vnote(-3); { MD m; vnote(static_cast<P2 *>(&m)->f2()); }
}
