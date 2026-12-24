extern "C" int printf(const char *, ...);
struct I { int v; explicit I(int x) : v(x) {} }; struct H { I a; H(I x) : a(x) {} }; struct K { I a; int b; K(I x, int y = 3) : a(x), b(y) {} };
H h1(I(2)); H h3{I(4)}; H h4 = H(I(5)); K k1(I(6), 7); K k2(I(8));
int main() { H l(I(9)); H l2(I(1 + 2)); printf("%d %d %d %d %d %d %d\n", h1.a.v, h3.a.v, h4.a.v, k1.a.v, k2.a.v, l.a.v, l2.a.v); }
