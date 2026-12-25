extern "C" int printf(const char *, ...);
struct D { int v; D(int k) : v(k) { printf("+%d ", v); } ~D() { printf("~%d ", v); } };
D mk(int k) { return D(k); } typedef D (*PF)(int); typedef D FT(int); using PA = PF[2];
PF fp = mk; D (&rf)(int) = mk; PA pa = {mk, mk}; FT *ft = mk; FT &fr = mk; struct S { PF f; static PF sf; PF g() { return mk; } }; PF S::sf = mk; namespace n { PF np = mk; }
int main() { fp(1); printf("|"); rf(2); printf("|"); pa[1](3); printf("|"); ft(4); printf("|"); fr(5); printf("|"); S s{mk}; s.f(6); printf("|"); S::sf(7); printf("|"); s.sf(8); printf("|"); n::np(9); printf("|"); s.g()(10); printf("|");
  PF l = mk; l(11); printf("|"); PF *pp = &l; (*pp)(12); (**pp)(13); printf("|"); const PF cl = mk; cl(14); static PF sl = mk; sl(15); printf("|"); D (&lr)(int) = mk; lr(16); auto al = mk; al(17); auto &ar = mk; ar(18); printf("\n"); return 0; }
