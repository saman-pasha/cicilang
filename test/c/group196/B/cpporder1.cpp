#include <string.h>
int *p; int k;
signed char a1 = 300;
void *r = memset(p, 0, sizeof(p));
int f(int *q) {
  signed char c = 301;
  auto g = [](int *z) { signed char d = 302;
    auto h = [](int *y) { k == 1; memset(y, 0, sizeof(y)); return 1; };
    memset(z, 0, sizeof(z)); return h(z); };
  memset(q, 0, sizeof(q));
  signed char e = 303;
  return g(q) + c + e; }
void *s = memset(p, 0, sizeof(p));
auto gl = [](int *z) { memset(z, 0, sizeof(z)); return 1; };
struct M { int m(int *q) { memset(q, 0, sizeof(q)); auto g = [](int *z) { memset(z, 0, sizeof(z)); return 1; }; return g(q); } };
signed char a2 = 304;
int h(int *q) { return [&] {
    memset(q, 0, sizeof(q)); return 2; }(); }
int main() { M m; return gl(p) + m.m(p); }
