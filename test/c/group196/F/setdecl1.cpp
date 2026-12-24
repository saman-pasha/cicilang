int g(int); int g(long); 
namespace n { int k(int); int k(long); int (*p)(int) = k; }
int (*a)(int) = g; int (*b)(long) = &g; int (*c)(long) = n::k; int (&r)(long) = g;
int (*f(bool x))(long) { if (x) return g; return n::k; }
template <class T> int ap(int (*f)(T), T t) { return f(t); }
struct M { int (*f)(long) = g; int (*k)(int) = &n::k; };
int main() { M m; using n::k; int (*q)(int) = k; int (&r2)(int) = g; return a(1) - 1 + b(2) - 20 + c(3) - 300 + r(1) - 10 + f(true)(1) - 10 + f(false)(1) - 100 + ap<long>(g, 2) - 20 + m.f(1) + m.k(1) - 11 - 1000 + 1 + q(1) + r2(1) - 1001 + n::p(4) - 4000 + 999; }
int g(int x) { return x; } int g(long x) { return x * 10; } int n::k(int x) { return x * 1000; } int n::k(long x) { return x * 100; }
