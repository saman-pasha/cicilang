// a call of an object through its conversion to a pointer to a function, a surrogate call (1.6.68), each as clang++ builds
// it: the conversion chooses the function, a derived class's object takes its base's conversion, and a const reference too
#include <cstdio>
using FP = int (*)(int);
int tw(int x) { return 2 * x; }
int th(int x) { return 3 * x; }
struct P { int k; operator FP() const { return k ? th : tw; } };
struct Q : P {};
int main() {
  P p{0}; P r{1}; Q q; q.k = 1; const P &cr = r;
  std::printf("%d %d %d %d\n", p(3), r(3), q(4), cr(5));
  return 0;
}
