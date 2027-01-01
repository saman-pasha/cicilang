// ... in a function template, in a member function, and a class nested in the local one (1.6.218)
extern "C" int printf(const char *, ...);
template <class T> int ft(T n) { static T s = 2; T v[3] = {}; struct L { T a = s; int b = sizeof(v); L() {} L(T x) : a(x + s) {} int t() { return (int) (a + b); } }; s += n; L p; L q(5); return p.t() * 100 + q.t(); }
struct M { int m; int g() { static int k = 3; struct I { int z = k + 1; struct J { int w = k; } j; }; I i; return i.z + i.j.w + m; } };
int main() { printf("%d %d %d\n", ft(1), ft(1.0), M{100}.g()); }
