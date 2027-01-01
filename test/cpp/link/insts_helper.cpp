// built by clang++: what insts_main.cpp calls, and calls of what it defines (1.6.148)
#include "insts.h"
#include <cstdlib>
template <class T> T thrice(T x) { return x * 3; }
template int thrice<int>(int);
template <class T> int Cell<T>::made = 0;
template <class T> Cell<T>::Cell(T x) : v(x) { ++made; }
template <class T> Cell<T>::~Cell() { --made; }
template <class T> T Cell<T>::get() const { return v; }
template <class T> T Cell<T>::dbl() const { return v + v; }
template struct Cell<int>;
int peek(const H &h) { return h.v * 10; }
bool operator==(const H &a, const H &b) { return a.v == b.v; }
int A::made = 0;
void *A::operator new(std::size_t n) { ++made; return std::malloc(n); }
void A::operator delete(void *p) { --made; std::free(p); }
namespace geo { int hv = 11; int S::k = 7; int gpeek(const G &g) { return g.x + 1; } }
int helper_side() {
  H h{4}; B *b = new B; b->v = 2; int m = B::made; delete b;
  Pair2<long> p{9, 4};
  return twice(5) + int(twice(1.5) * 10) + poke(h) + m * 1000 + B::made * 100 + int(p.sum() * p.diff()) + geo::mv + int(geo::S::name[0]) + Pair2<long>::tag * 10000;
}
