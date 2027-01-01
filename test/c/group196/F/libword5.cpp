#include <functional>
#include <numeric>
#include <vector>
struct S { int a; };
int f(S s) { return std::plus<S>()(s, s).a; }
int g() { std::vector<double> d(3); int *u = std::accumulate(d.begin(), d.end(), (int *)0); return u != nullptr; }
bool h(S s) { return std::negate<S>()(s).a; }
int main() { return 0; }
