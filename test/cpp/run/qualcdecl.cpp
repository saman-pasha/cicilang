// qualcdecl.cpp (1.6.68): a qualified call of a C function beside a block's object of its name -- `::puts' and `std::puts'
// beside `int puts', twice, in a nested block, and `std::remove' beside `long remove' after <fstream>, whose table holds the
// algorithm's template under the name -- calls the function, and the object keeps its type after the call: the call's
// declaration went into the object's frame over it, and `puts - 4' was arithmetic on a function to the desugaring; and
// two calls of `std::remove' in one function, with no object of its name, keep the frame's road
#include <fstream>
#include <cstdio>
static int twice(const char *a, const char *b) { std::FILE *f = std::fopen(a, "w"); std::fclose(f); f = std::fopen(b, "w"); std::fclose(f);
  return std::remove(a) + std::remove(b); }
int main() {
  int puts = 4;
  ::puts("one"); std::puts("two");
  { long remove = 7; std::FILE *f = std::fopen("qualcdecl.tmp", "w"); std::fclose(f); int r = std::remove("qualcdecl.tmp");
    std::printf("%ld %d\n", remove * 2, r); }
  ::puts("three");
  int k = puts - 4, t = twice("qualcdecl.a", "qualcdecl.b");
  std::printf("%d %d %d\n", puts, k, t);
  return puts - 4;
}
