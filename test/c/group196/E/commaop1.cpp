extern "C" int printf(const char *, ...);
struct Op { int k; int operator,(int j) { return k + j; } }; struct P { int k; }; P operator,(P a, P b) { return P{a.k * b.k}; }
int main() { Op o{7}; int r = (o, 1); P a{3}, b{4}; P c = (a, b); printf("%d %d\n", r, (a, b).k + c.k); int z = (1, 2, r); printf("%d\n", z); }
