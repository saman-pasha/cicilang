// a virtual call over a call's value that has a destructor: the object once, destroyed at the statement's end (1.6.214)
#include <cstdio>
struct Node { virtual ~Node() = default; virtual int v() const = 0; int w() const { return 1; } };
struct Lit : Node { int k; explicit Lit(int d) : k(d) {} int v() const override { return k; } };
static Lit g(8), g2(9); static int n = 0;
struct P { int i; explicit P(int q) : i(q) { std::printf("P%d ", i); } P(const P &o) : i(o.i) { std::printf("C%d ", i); } ~P() { std::printf("~P%d ", i); } Node *operator->() const { return i % 2 ? &g : &g2; } Node &operator*() const { return *operator->(); } };
static P mk() { return P(++n); }
int main() { std::printf("%d\n", mk()->w()); std::printf("%d\n", mk()->v()); std::printf("%d\n", (*mk()).v()); if (mk()->v() == 9) std::printf("nine\n"); int a = mk()->v() + mk()->v(); std::printf("%d %d\n", a, n); return 0; }
