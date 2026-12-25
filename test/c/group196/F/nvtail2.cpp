extern "C" int printf(const char *, ...);
template <class T> long off(T *t, void *m) { return (char *) m - (char *) t; }
struct VP { virtual ~VP() {} };
struct K1 { virtual ~K1() {} int k : 3; }; struct L1 : K1 { int l : 7; char m; };
struct K2 : virtual VP { int k : 3; }; struct L2 : K2 { int l : 7; char m; };
struct K3 { K3() {} int a; char c; }; struct L3 : K3 { int l : 7; char m; };
struct K4 { K4() {} int a; char c; int b : 3; }; struct L4 : K4 { long l : 7; int l2 : 20; char m; };
struct K5 { K5() {} int a; short c; }; struct L5 : K5 { short l : 7; unsigned char u : 2; int : 0; char m; };
struct K6 : virtual VP { char k; }; struct L6 : K6 { int l : 25; char m; }; struct M6 : L6 { int z : 2; bool b : 1; char n; };
struct E {}; struct L7 : E { int l : 7; char m; }; struct K8 : virtual VP { bool a : 1; }; struct L8 : K8 { bool b : 1; bool c : 1; char m; }; struct M8 : virtual L8 { int q : 9; char n; };
int main() { L1 a; L2 b; L3 c; L4 d; L5 e; L6 f; M6 g; L7 h; L8 i; M8 j; printf("%ld %ld %ld %ld %ld %ld %ld %ld %ld %ld %ld\n", off(&a, &a.m), off(&b, &b.m), off(&c, &c.m), off(&d, &d.m), off(&e, &e.m), off(&f, &f.m), off(&g, &g.n), off(&h, &h.m), off(&i, &i.m), off(&j, &j.n), off(&j, (L8 *) &j));
  printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof a, sizeof b, sizeof c, sizeof d, sizeof e, sizeof f, sizeof g, sizeof h, sizeof i, sizeof j); a.k = 3; a.l = -5; a.m = 9; b.k = 3; b.l = -5; b.m = 9; g.l = -100000; g.z = 1; g.b = 1; g.n = 5; printf("%d %d %d %d %d %d %d %d %d %d\n", a.k, a.l, a.m, b.k, b.l, b.m, g.l, g.z, g.b, g.n); return 0; }
