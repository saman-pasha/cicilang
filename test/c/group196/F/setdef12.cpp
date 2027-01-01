int g(int x) { return x + 1; } int g(long x) { return x * 2; }
struct P { int (*a)(int); int (*b)(long); int k; int m() { return b(5); } }; P r() { return {g, g}; } int main() { P *p = new P{g, g, 3}; int k = p->m(); delete p; return P{g, g}.b(9) - 18 + r().m() - 10 + k - 10; }
