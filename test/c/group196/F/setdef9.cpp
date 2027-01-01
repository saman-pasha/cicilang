int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
struct P { int (*a)(int); int (*b)(long); int k; }; struct Q { P p; int (*c[2])(int); }; int main() { Q q = {g, g, 4, g, g}; return q.c[1](5) - 6; }
