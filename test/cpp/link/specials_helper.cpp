#include "specials.h"
int q_live = 0;
Q::Q(int k) : v(k) { ++q_live; }
Q &Q::operator+=(const Q &o) { v += o.v; return *this; }
Q::operator int() const { return v * 10; }
Q Q::operator-() const { return Q(-v); }
Q operator-(const Q &a, const Q &b) { return Q(a.v - b.v); }
R::R(int k, int m) : Q(k), w(m) {}
int VB::f() const { return n + 1; }
int helper_run(int x) {
  Q a(x), b = a;
  a += b;
  Q c = a + b;
  int r = c(2) + (c == a) + (int)(-c);
  R s(3, 4); R t = s;
  Q l = 7_q;
  VB *p = new VB(5); r += p->f(); delete p;
  return r + t.v + t.w + l.v;
}
