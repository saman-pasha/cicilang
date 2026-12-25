extern "C" int printf(const char *, ...);
struct A { int a; A(int x) : a(x) {} }; struct M { int m = 7; }; struct Z { Z(int) {} }; struct P { int p; };
struct G : M, A { int k = 3; }; struct I : M, Z { int k = 3; }; struct J : P, A { int k; }; struct K : M, P { int k = 2; }; struct L : A { int k = 9; };
int main() { G g{ {}, { 1 } }; printf("%d %d %d\n", g.a, g.m, g.k); I i{ {}, 5, 6 }; printf("%d %d\n", i.k, i.m); J j{ { 4 }, 5, 6 }; printf("%d %d %d\n", j.p, j.a, j.k); K k{ {}, { 8 } }; printf("%d %d %d\n", k.m, k.p, k.k); L l{ 5 }; printf("%d %d\n", l.a, l.k); G h{ {}, 2, 4 }; printf("%d %d %d\n", h.a, h.m, h.k); }
