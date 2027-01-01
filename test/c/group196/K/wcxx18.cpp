#include <utility>
#include <vector>
struct P { int a, b; };
int f(std::pair<int, int> &p, P &r) {
  std::pair<int, int> pp = p; P rr = r; P r3; P r4{1, 2}; std::pair<int, int> p2; std::pair<int, int> p3(1, 2);
  auto [s1, s2] = p;
  return 0; }
