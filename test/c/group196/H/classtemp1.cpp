// a call's value of such a class used where it stands, a throw beside it (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag make(int k) { Bag b; if (k < 0) throw k; b.add(k); return b; }
static int f(bool c) { return c ? make(5).sum() : 0; }
static int g(int k) { if (k > 0 && make(k).sum() > 2) return 1; return make(2).sum() + make(3).sum(); }
int main() { std::printf("%d %d %d %d\n", f(true), f(false), g(1), g(9)); try { std::printf("%d\n", make(1).sum() + make(-2).sum()); } catch (int e) { std::printf("caught %d\n", e); } int s = 0; for (int i = 0; i < 3; i++) s += make(i).sum(); std::printf("%d\n", s); return 0; }
