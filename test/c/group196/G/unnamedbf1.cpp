// an unnamed bit-field is no element of an aggregate: arguments by an overload, pointers, references, an enumeration's and a class's member after one (1.6.196)
char sb[2] = "s"; int k; struct P { int a; int : 8; int *b; const char *c; }; struct Q { int a; int : 0; int *b; const char *c; int f() const { return a; } };
struct R { int a; int : 8; int &b; int c; };
int g(P p) { return p.c[0]; } int g(Q p, int) { return p.c[0] + p.f(); } int g(int, R r) { return r.c; }
int main() { __builtin_printf("%d %d %d\n", g({ 1, &k, sb }), g({ 1, &k, sb }, 2), g(1, { 1, k, 2 })); R r = { 1, k, 3 }; return r.c; }
