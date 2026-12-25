// the same in C++: a class's member functions and a reference
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct buf {
  own char *d; char *e tie d;
  void init(const char *s) noexcept { free(d); d = strdup(s); e = d; }
  void grow() noexcept { size_t k = e - d; own char *t = (char *)realloc(d, 40); if (!t) return; d = move(t); e = d + k; }
  void step() noexcept { if (e && *e) e++; }
  const char *rest() const noexcept tie this { return e ? e : ""; }
};
static void drop(buf &b) noexcept { free(b.d); b.d = nullptr; b.e = nullptr; }
int main() { buf b = {}; b.init("abc"); b.step(); b.grow(); b.step(); puts(b.rest()); drop(b); b.init("z"); puts(b.rest()); drop(b); return 0; }
