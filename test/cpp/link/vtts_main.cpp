// built by cicilang++: XD's, YT's, MX's constructors and destructors and KD's key function; main prints what each noted (vtts.h)
#include <cstdio>
#include "vtts.h"
int vlog[96];
int vn;
XD::XD() { vnote(fc()); vnote(static_cast<VD2 *>(this)->g2()); vnote(static_cast<VB *>(this)->fc()); }
XD::~XD() { vnote(fc()); vnote(static_cast<VD2 *>(this)->g2()); }
YT::YT() { vnote(fc()); vnote(g2()); }
YT::~YT() { vnote(t); }
int KD::key() const { return k + 1; }
MX::MX() { vnote(static_cast<P2 *>(this)->f2()); vnote(f2()); }
MX::~MX() { vnote(static_cast<P2 *>(this)->f2()); }
int main() {
  helper_run();
  vnote(-4); { YT y; vnote(static_cast<VB *>(&y)->fc()); vnote(static_cast<VD2 *>(&y)->g2()); }
  vnote(-5); { MD m; P2 *p = &m; vnote(p->f2()); }
  for (int i = 0; i < vn; i++) std::printf("%d%c", vlog[i], i + 1 < vn ? ' ' : '\n');
  return 0;
}
