// references and pointers to a member that owns, through an object, a pointer, a reference and a local reference (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
struct Box { Bag in; int k; Bag &get() { return in; } Bag *p() { return &in; } };
static Bag &pass(Bag &b) { return b; }
static Bag &part(Box &b) { return b.in; }
static Bag &arrow(Box *b) { return b->in; }
static Bag &star(Bag *b) { return *b; }
static const Bag &cpart(const Box &b) { return b.in; }
static Bag &local(Box &b) { Bag &r = b.in; return r; }
int main() { Box x = {}; x.get().add(1); x.p()->add(2); pass(x.in).add(3); part(x).add(4); arrow(&x).add(5); star(&x.in).add(6); local(x).add(7); std::printf("%d %d\n", x.in.n, cpart(x).n); return 0; }
