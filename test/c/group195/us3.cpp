extern "C" int printf(const char *, ...);
namespace n { int f(int x) { return x + 1; } int v = 2; } int main() { int f = 5; auto g = [f](int v) { return n::f(f) + n::v * v; }; int &v = n::v; v = 8; printf("%d %d\n", g(3), n::v); int (*p)(int) = n::f; int *q = &n::v; printf("%d %d\n", p(f), *q); }
