#include <vector>
#include <string>
namespace n { typedef int T [[deprecated("nT")]]; struct [[deprecated]] K { int x; }; T gt; enum { A1 [[deprecated]], A2 }; [[deprecated]] int nf(); }
typedef long T;
T t0; n::T t1; n::K k0; std::vector<n::T> vt;
int a1 = n::A1;
class Q { public: [[deprecated("m1")]] int m1() const { return 1; } int m2() { return m1(); }
  __attribute__((deprecated)) int m3(int); int m4 __attribute__((deprecated("m4!"))); static int sf() __attribute__((deprecated));
  [[deprecated]] Q(int); Q(); [[deprecated("x, y")]] int x, y; std::vector<int> v [[deprecated]]; };
int Q::m3(int z) { return m1() + z; }
struct D : Q { int d() { return m1(); } };
struct [[deprecated]] B0 { }; struct D2 : B0 { };
void h(Q q, Q *p, const Q &r, D d) {
  q.m1(); p->m1(); r.m1(); q.m3(1); q.m4 = 2; Q::sf(); q.x = q.y; (*p).m4 = 1;
  Q q2; d.m1();
  auto l = [&] { return q.m4; };
  int (Q::*pm)() const = &Q::m1;
}
template <class U> int tt(U u) { return u.m1(); }
template <class U> [[deprecated]] int td(U u) { n::T x = 1; return x; }
using namespace n;
K k1;
int main() { int m1 = 1; n::T loc = m1; return A1; }
