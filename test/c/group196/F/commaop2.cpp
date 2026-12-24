extern "C" int printf(const char *, ...);
struct M { int d; M &operator,(int x) { d = x; return *this; } }; struct N { int k; }; N operator,(N a, N b) { return N{a.k * 10 + b.k}; }
int main() { M m{1}; m, 42; printf("%d\n", m.d); (m, 7); printf("%d\n", m.d); int r = (m, 8).d; printf("%d %d\n", r, m.d); N a{1}, b{2}; N c = (a, b); printf("%d\n", c.k); for (int i = 0; i < 2; m, 100 + i, i++) {} printf("%d\n", m.d); return 0; }
