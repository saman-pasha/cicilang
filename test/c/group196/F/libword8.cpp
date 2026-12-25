#include <algorithm>
#include <functional>
#include <iterator>
#include <numeric>
#include <string>
#include <utility>
#include <vector>
struct S { int a; };
struct P { P(int) {} };
void b() { std::vector<int *> v(3); std::copy(v.begin(), v.end(), std::vector<int>(3).begin()); }
int main() { return 0; }
