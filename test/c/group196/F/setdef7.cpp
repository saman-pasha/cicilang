int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
struct A { int (*a[2])(int); A() : a{g, &g} {} }; int main() { A a; return a.a[1](1) - 2; }
