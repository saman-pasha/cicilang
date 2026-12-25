#include <algorithm>
#include <functional>
#include <iterator>
#include <numeric>
#include <string>
#include <utility>
#include <vector>
struct S { int a; };
struct P { P(int) {} };
void f() { std::vector<P> v(2); }
int main() { return 0; }
