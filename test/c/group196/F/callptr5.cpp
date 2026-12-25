#include <utility>
template <class F, class... A> int ap2(F fn, A &&...a) { return fn(std::forward<A>(a)...); }
enum E { X = 3 }; int f(int a) { return a; } int g(const char *s) { return *s; } int h(const char *a, int &b) { return *a + ++b; }
int main() { int k = 3; return ap2(f, 3) + ap2(f, X) + ap2(g, "abc") - 97 + ap2(h, "a", k) - 97 - 4 - 6 + ap2(f, k) - 4; }
