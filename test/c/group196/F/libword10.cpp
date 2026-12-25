#include <algorithm>
#include <functional>
#include <vector>
struct S { int a; };
void a() { std::vector<S> v(2); std::vector<int> w(2); std::transform(v.begin(), v.end(), w.begin(), [](int k) { return k; }); }
int main() { return 0; }
