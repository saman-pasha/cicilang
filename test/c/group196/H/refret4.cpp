// a reference result of an object that owns, through *this, a pointer, a pointer's member, an index and a conditional (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } Bag &me() { return *this; } };
struct Box { Bag in; Bag *q; };
static Bag &star(Bag *b) { return *b; }
static Bag &deep(Box *b) { return *b->q; }
static Bag &idx(Bag *b, int i) { return b[i]; }
static Bag &cond(Bag *b, Bag *c, int i) { return i ? *b : *c; }
static const Bag &cstar(const Bag *b) { return *b; }
int main() { Box x = {}; x.q = &x.in; star(&x.in).add(6); deep(&x).add(7); idx(&x.in, 0).add(8); cond(&x.in, &x.in, 1).add(9); x.in.me().add(3); std::printf("%d %d\n", x.in.n, cstar(&x.in).n); return 0; }
