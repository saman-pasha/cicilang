// arraymembers.cpp (1.6.69): an array member of a class with no default constructor deletes its holder's implicit default
// constructor, as a plain member does, and the holder is taken where nothing default-constructs it -- named by sizeof, given
// its elements in braces, a library class's array among them: `member_not_constructed('M', 0)' at the holder's definition
#include <cstdio>
#include <stdexcept>
struct M { int v; M(int x) : v(x) {} };
struct H { M a[2]; int n; };
struct E { std::runtime_error e[2]; int n; };
int main() {
  H h = {{M(1), M(2)}, 3};
  E e = {{std::runtime_error("r0"), std::runtime_error("r1")}, 4};
  std::printf("%zu %zu %d %d %d %s %s %d\n", sizeof(H), sizeof(E), h.a[0].v, h.a[1].v, h.n, e.e[0].what(), e.e[1].what(), e.n);
  return 0;
}
