#include "specials.h"
Q::Q(const Q &o) : v(o.v) { ++q_live; }
Q::~Q() { --q_live; }
int Q::operator()(int k) const { return v * k; }
bool Q::operator==(const Q &o) const { return v == o.v; }
Q operator+(const Q &a, const Q &b) { Q r(a); r += b; return r; }
Q operator""_q(unsigned long long k) { return Q((int)k); }
VB::~VB() { std::printf("~VB %d\n", n); }
int main() {
  {
    Q a(2), b(5); Q c = a + b; int i = c; Q d = -c; Q e = c - a; R s(1, 2); R t = s; Q n = 9_q;
    std::printf("%d %d %d %d %d %d %d %d\n", c(3), i, (int)(a == b), d.v, e.v, t.v, t.w, n.v);
    VB *p = new VB(4); std::printf("%d\n", p->f()); delete p;
  }
  std::printf("%d live %d\n", helper_run(3), q_live);
  return 0;
}
