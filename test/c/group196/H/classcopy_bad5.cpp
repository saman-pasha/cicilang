// ... returned by its name (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct Bag { vector<int> v; const char *n; int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag mk() { char t[4] = "ab"; Bag a = {}; push(a.v, 1); a.n = t; Bag c = a; return c; }
int main() { Bag b = mk(); std::printf("%d %s\n", b.sum(), b.n); return 0; }
