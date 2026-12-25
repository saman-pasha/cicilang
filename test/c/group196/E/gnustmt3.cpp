extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} ~X() { printf("~%d ", k); } int g() const { return k; } int &r() { return k; } };
struct P { int a, b; };
P mp(const X &x) { return P{ x.k, 2 }; }
int main() { X b(5); int i = ({ X(3).g(); }); printf("%d\n", i); i = ({ int j = 4; X(j).g() + j; }); printf("%d\n", i); P p = ({ mp(X(6)); }); printf("%d\n", p.a); printf("%d\n", ({ mp(X(7)); }).a); printf("%s\n", ({ X(8).g() ? "y" : "n"; })); ({ X(1).g(); }); printf("\n"); return ({ X(9).g(); }); }
