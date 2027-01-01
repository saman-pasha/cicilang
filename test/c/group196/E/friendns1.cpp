// a friend template that its class alone defines is of the class's namespace, by its symbol
extern "C" int printf(const char *, ...);
namespace n { template <class T> struct W { T v; template <class U> friend U tf(const W<T> &, U u) { static int c; c++; return u + c; } }; struct P { int k; template <class U> friend int pf(P p, U u) { return p.k + u; } }; }
struct G { template <class U> friend int gf(G, U) { return 5; } };
int t1(const n::W<int> &, int) asm("_ZN1n2tfIiEET_RKNS_1WIiEES1_"); int p1(n::P, int) asm("_ZN1n2pfIiEEiNS_1PET_"); int g1(G, int) asm("_Z2gfIiEi1GT_");
int main() { n::W<int> w{3}; n::W<char> x{'a'}; n::P p{4}; G g; printf("%d %d %d %d\n", tf(w, 4), tf(x, 5), pf(p, 1), gf(g, 1)); printf("%d %d %d\n", t1(w, 4), p1(p, 2), g1(g, 1)); }
