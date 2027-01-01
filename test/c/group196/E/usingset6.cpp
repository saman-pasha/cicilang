namespace a { int f(int x) { return x + 1; } }
namespace b { int f(double x) { return x * 10; } }
using a::f; using b::f;
int main() { int (*p)(char) = f; auto q = f; void *v = f; f; return 0; }
