#include <string>
typedef int (*FP)(int); enum E { X = 3 }; int f(int a) { return a; } int g(const std::string &s) { return s.size(); }
template <class F, class... A> int ap2(F fn, A &&...a) { return fn(std::forward<A>(a)...); }
int main() { FP p = f; return ap2(g, "abc") - 3 + ap2(f, 3) - 3 + ap2(p, X) - 3; }
