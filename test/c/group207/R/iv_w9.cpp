#include <vector>
#include <initializer_list>
#include <map>
#include <set>
#include <string>
#include <compare>
struct L { L(std::initializer_list<int> l) { } };
void f(std::initializer_list<int> l) { }
std::vector<int> r(double d) { return {1, d}; }
struct C { C(double d) : m{1, d} { } std::vector<int> m; };
int main() {
  double d = 2.0; int i = 3; long k = 4; std::vector<int> v;
  std::vector<int> v1{d};
  std::vector<int> v3{1, k};
  std::vector<int> v5{1, d, k};
  L a{d};
  f({1, d});
  std::vector<unsigned> u{1, i};
  std::set<int> s{d};
  v = {d};
  v.assign({1, k});
  new std::vector<int>{1, k};
  int *p = nullptr; char *c = nullptr;
  (void)(p <=> 1);
  (void)(p <=> c);
  int j = 3;
  return 0;
}
