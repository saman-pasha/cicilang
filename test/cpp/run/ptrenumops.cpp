// ptrenumops.cpp (1.6.69): a free operator over a pointer and an unscoped enumeration is called, where the built-in operator
// over the pair is refused -- `p == e1', `e1 < p' and `vp + e2' -- which 1.6.68's rule of the operands over a pointer keeps
#include <cstdio>
enum E { e1 = 1, e2 = 2 };
bool operator==(int *p, E e) { return p != nullptr && e == e1; }
bool operator<(E e, int *p) { return p != nullptr && e == e1; }
int operator+(void *p, E e) { return p != nullptr ? 40 + e : 0; }
int main() {
  int x = 0; int *p = &x; void *vp = p;
  std::printf("%d %d %d\n", p == e1, e1 < p, vp + e2);
  return 0;
}
