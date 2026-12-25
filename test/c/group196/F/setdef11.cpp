int g(int x) { return x + 1; } int g(long x) { return x * 2; }
struct P { int (*a)(int); int (*b)(long); int k; }; int f(P p) { return p.b(2); } int main() { return P{g, g}.b(9) - 18 + f({g, g, 2}) - 4 + f(P{&g, g}) - 4; }
