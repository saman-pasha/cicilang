namespace n { int a(int x) { return x; } }
int g(int x) { return n::f(x); }
namespace n { int f(int x) { return x + 1; } }
int main() { return g(1); }
