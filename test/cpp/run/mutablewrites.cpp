// writes of mutable members through const objects (1.6.172): a global's, a local's, an array member's, a nested member's, through a
// pointer to const and in a const member function -- an object with a mutable member is no constant of the unit
#include <cstdio>
struct In { int z; };
struct S { int m; mutable int mu; mutable int arr[2]; mutable In in; };
const S cs = {1, 2, {3, 4}, {5}};
struct W { mutable int hits = 0; int get() const { return ++hits; } };
const W w;
int bump(const S *p) { p->mu += 10; p->arr[1] = 7; p->in.z++; return p->mu; }
int main() { cs.mu = 5; const S loc = {3, 4, {0, 0}, {1}}; loc.mu = 9; loc.arr[0] = 2; std::printf("%d %d %d %d %d %d %d\n", cs.m + cs.mu, loc.mu + loc.arr[0], w.get(), w.get(), bump(&cs), cs.arr[1], cs.in.z); return 0; }
