#include <cstdio>
struct Z { typedef unsigned size_type; size_type size() const { return 1; } static size_type cnt(); size_type mm; };
template <class T> struct Y { typedef unsigned long size_type; size_type size() const { return 1; } using value_type = T; T val(); value_type vt() const; };
typedef unsigned U; U fu(); struct W { U u() const; const Z &z() const; unsigned plain(); };
int f(int i, Z &z, Y<int> &y, Y<unsigned> &yu, W &w) {
  std::printf("%d %d %d %d", z.size(), Z::cnt(), y.size(), w.u());
  bool b = i < z.size();
  b = i < Z::cnt();
  b = i < y.size();
  b = i < yu.val();
  b = i < yu.vt();
  b = i < fu();
  b = i < w.u();
  b = i < w.z().size();
  b = i < w.plain();
  b = i < z.mm;
  return b; }
