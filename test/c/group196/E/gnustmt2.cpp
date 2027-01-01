extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} X(const X &o) : k(o.k + 100) { printf("c%d ", k); } ~X() { printf("~%d ", k); } int g() const { return k; } X np() const { return X(k + 2); } }; struct P { int a, b; P m() const { return P{ b, a }; } };
P mp() { return P{ 1, 2 }; }
int main() { X b(5); printf("%d\n", ({ mp(); }).a); printf("%d\n", ({ X(9); }).k); printf("%d\n", ({ b.np(); }).k); printf("%d\n", ({ int j = 3; X(j).np(); }).g()); X c = ({ int j = 1; X(j).np(); }); printf("%d\n", c.k); X d = ({ b; }); printf("%d\n", d.k); ({ X(77); }); printf("\n"); ({ int j = 2; X q(j); q; }); printf("\n"); P p = ({ mp().m(); }); printf("%d\n", p.a); printf("%d\n", ({ X q(8); q; }).k); return 0; }
