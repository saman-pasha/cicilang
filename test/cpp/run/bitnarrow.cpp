// bitnarrow.cpp -- a bit-field whose width the target holds narrows not in a braced list ([dcl.init.list]/7.4; 1.6.97), as
// clang++ takes it: a signed one into a signed char, an unsigned one into an unsigned char and into a signed char one bit
// wider than it, named through an object and through a pointer
#include <cstdio>
struct B { int x : 4; unsigned y : 7; unsigned z : 8; };
int main() {
  B b{-3, 100, 200};
  B *p = &b;
  signed char c{b.x};
  unsigned char d{p->z};
  signed char e{b.y};
  short f{p->x};
  std::printf("%d %d %d %d\n", c, d, e, f);
  return 0;
}
