// built by cicilang++ beside insts_helper.cpp, which clang++ builds (1.6.148): function and class templates' explicit
// instantiations, friends declared only in their class, a class's own allocation functions, static data members and a
// namespace's objects, each unit defining a part and calling the other's
#include "insts.h"
#include <cstdio>
#include <cstdlib>
template <class T> T twice(T x) { return x + x; }
template int twice<int>(int);
template double twice(double);
template struct Pair2<long>;
int poke(H &h) { return ++h.v; }
int B::made = 0;
void *B::operator new(std::size_t n) { ++made; return std::malloc(n); }
void B::operator delete(void *p) { --made; std::free(p); }
namespace geo { int mv = 13; const char *S::name = "geo"; }
int main() {
  H a{4}, c{4};
  { Cell<int> x(21); std::printf("%d %d %d %d\n", thrice(7), x.get(), x.dbl(), Cell<int>::made); }
  A *p = new A; p->v = 1; int am = A::made; delete p;
  geo::G g{6};
  std::printf("%d %d %d %d %d %d %d %d\n", peek(a), a == c, am, A::made, Cell<int>::made, geo::hv, geo::S::k, gpeek(g));
  std::printf("%d\n", helper_side());
  return 0;
}
