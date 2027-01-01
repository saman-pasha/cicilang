// a class that holds a vector and a borrow: the copy's borrow is the source's
#include <utility>
#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct Bag { vector<int> v; const char *n; int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
int main() { char *t = (char *)std::malloc(4); defer(t) { std::free(t); } t[0] = 'a'; t[1] = 0;
  Bag a = {}; push(a.v, 1); a.n = t; Bag b = a; std::printf("%d %s\n", b.sum(), b.n); Bag c = std::move(a); std::printf("%d %s\n", c.sum(), c.n); b = c; std::printf("%d %s\n", b.sum(), b.n); return 0; }
