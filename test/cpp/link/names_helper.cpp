#include "names.h"
int twice(int x) { return 2 * x; }
double twice(double x) { return 2.0 * x; }
namespace geo { int area(int w, int h) { return w * h; } namespace in { int depth() { return 7; } } }
int Acc::add(int k) { n += k; return n; }
int Acc::rv() && { return n + 200; }
int helper_refs(int x) { Acc a{x}; return a.lv(); }
int helper_calls(int x) { Acc a{1}; a.add(x); return triple(x) + (int)geo::perim(x, 1) + a.get() + Acc::made(2, 3); }
static Box kept{0};
Box &pick(int i) { kept.v = 10 * i; return kept; }
Pt pick(double d) { return Pt{2 * d}; }
