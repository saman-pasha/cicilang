#include <vector>
int f(std::vector<int> v) {
  int s = 0;
  for (int k = 0;
       auto x : v) s += x + k;
  for (auto w = v; auto x : w) for (int z = 1; int y : w) s += x * y * z;
  for (;;) break;
  return s;
}
