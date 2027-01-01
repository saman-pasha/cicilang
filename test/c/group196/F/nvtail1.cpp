// what follows the base-subobject form of a class with a virtual base: its bit-fields, bases and marked members end where their data ends (1.6.214; the Itanium ABI 2.4)
extern "C" int printf(const char *, ...);
template <class T> long off(T *t, void *m) { return (char *) m - (char *) t; }
struct VP { virtual ~VP() {} }; struct V { int v; }; struct E {};
struct N1 { N1() {} int a; char c; }; struct N2 { virtual int f() { return 1; } short s; };
struct A1 : N1, virtual V { }; struct B1 : A1 { char m; };
struct A2 : N1, virtual V { char x; }; struct B2 : A2 { char m; bool b : 2; };
struct A3 : virtual V, N1 { short s : 9; }; struct B3 : A3 { unsigned char u : 7; char m; };
struct A4 : N2, virtual VP { long l : 33; }; struct B4 : A4 { int k : 7; short n; }; struct C4 : B4, virtual A3 { char z; };
struct A5 : virtual V, E { [[no_unique_address]] N1 n; }; struct B5 : A5 { char m; };
struct A6 : virtual V { [[no_unique_address]] E e; char c : 1; }; struct B6 : A6, E { char d : 1; E e2; char m; };
struct A7 : virtual V { int i : 5; int : 0; }; struct B7 : A7 { char m; };
struct A8 : virtual V { bool a : 1, b : 1; }; struct B8 : A8 { bool c : 1; char m; }; struct C8 : B8, A1 { char n; }; struct D8 : virtual C8 { char o; };
int main() { B1 a; B2 b; B3 c; B4 d; C4 e; B5 f; B6 g; B7 h; B8 i; C8 j; D8 k;
  printf("%ld %ld %ld %ld %ld\n", off(&a, &a.m), off(&b, &b.m), off(&c, &c.m), off(&d, &d.n), off(&e, &e.z)); printf("%ld %ld %ld %ld %ld %ld %ld\n", off(&f, &f.m), off(&g, &g.m), off(&g, &g.e2), off(&h, &h.m), off(&i, &i.m), off(&j, &j.n), off(&k, &k.o));
  printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof a, sizeof b, sizeof c, sizeof d, sizeof e, sizeof f, sizeof g, sizeof h, sizeof i, sizeof j, sizeof k);
  printf("%ld %ld %ld %ld %ld %ld\n", off(&a, (V *) &a), off(&b, (V *) &b), off(&c, (V *) &c), off(&e, (A3 *) &e), off(&g, (V *) &g), off(&k, (V *) &k));
  c.s = -7; c.u = 5; c.m = 9; c.v = 77; d.l = 1L << 31; d.k = -3; d.n = 12; d.s = 4; printf("%d %d %d %d %ld %d %d %d\n", c.s, c.u, c.m, c.v, (long) d.l, d.k, d.n, d.s); i.a = 1; i.b = 0; i.c = 1; i.m = 3; i.v = 8; printf("%d%d%d %d %d\n", i.a, i.b, i.c, i.m, i.v); return 0; }
