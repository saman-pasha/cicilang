// ... whose borrow outlives its source: the copy holds what its source holds (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct Bag { vector<int> v; const char *n; int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
int main() { char *t = (char *)std::malloc(4); t[0] = 'a'; t[1] = 0; Bag a = {}; push(a.v, 1); a.n = t; Bag b = a; std::free(t); std::printf("%d %s\n", b.sum(), b.n); return 0; }
