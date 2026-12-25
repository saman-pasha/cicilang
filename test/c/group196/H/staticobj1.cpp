// static locals of classes that own (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <utility>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
struct Name { own char *p; Name(const char *s) : p(strdup(s)) {} ~Name() { std::free(p); } void set(const char *s) { std::free(p); p = strdup(s); } const char *get() const { return p; } };
static Bag &shared() { static Bag b; return b; }
static const char *label(const char *s) { static Name n("first"); if (s) n.set(s); return n.get(); }
static int use(int k) { static Bag b; b.add(k); int *p = &b.v[0]; *p += 1; Bag c = b; c.add(100); return b.sum() + c.n; }
int main() { shared().add(1); shared().add(2); std::printf("%d %d\n", shared().sum(), shared().n); std::puts(label(nullptr)); std::puts(label("second")); use(1); std::printf("%d\n", use(2)); return 0; }
