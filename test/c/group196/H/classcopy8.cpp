// new objects and temporaries made of an aggregate object (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static int take(Bag b) { b.add(9); return b.sum(); }
int main() { Bag *p = new Bag; p->n = 0; p->add(1); Bag *q = new Bag(*p); q->add(2); Bag *r = new Bag{*q}; r->add(3); std::printf("%d %d %d\n", p->sum(), q->sum(), r->sum());
  std::printf("%d %d\n", take(Bag(*p)), take(*q)); delete p; delete q; delete r; return 0; }
