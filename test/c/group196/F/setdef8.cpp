int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
struct P { int (*a)(int); int (*b)(long); int k; }; P r[2] = {{g, g, 2}, g, g, 3}; int main() { return r[1].b(2) - 4; }
