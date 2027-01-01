namespace n { namespace m { int a(int x) { return x; } } }
int g(int x) { int (*p)(int) = &n::m::f; return p(x) + ::n::k; }
namespace n { namespace m { int f(int x) { return x + 1; } } int k = 4; }
int main() { return g(1); }
