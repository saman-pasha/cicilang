// ... made of another object, of a call's value, by each form (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; int m() const { return n; } void add(int x) { push(v, x); n++; } };
static Bag make(int k) { Bag b = {}; b.add(k); return b; }
static int next(const Bag &a) { static Bag s = a; static Bag t(a); static Bag u = make(4); static Bag w{a}; s.add(1); t.add(2); u.add(3); w.add(4); return s.n * 1000 + t.n * 100 + u.n * 10 + w.n; }
int main() { Bag a = {}; a.add(1); next(a); std::printf("%d %d\n", next(a), a.n); return 0; }
