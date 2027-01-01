extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
struct P { int (*a)(int); int (*b)(long); int k; }; P p{g, g, 1}; P q = {&g, &g}; static P r[2] = {{g, g, 2}, g, g, 3}; struct Q { P p; int (*c[2])(int); } qq = {{g, g, 4}, {g, g}};
int main() { P s{g, g, 5}; P t = {.a = g, .b = g}; printf("%d %d %d %d %d %d %d\n", p.a(1) + p.b(2), q.a(3), r[1].b(4), qq.c[1](5), s.b(6), t.a(7), P{g, g}.b(9)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
