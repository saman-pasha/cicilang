#include <algorithm>
#include <cstdio>
#include <ranges>
#include <vector>
int main() {
  std::vector<int> v{1, 2, 3, 4};
  auto t = v | std::views::transform([](int x) { return x * 2; });
  int s = 0; for (int x : t) s = s * 10 + x;
  int out[4]; std::transform(v.begin(), v.end(), out, [](int x) { return x + 1; }); std::reverse(out, out + 4);
  printf("%d %d %d\n", s, out[0], out[3]);
}
